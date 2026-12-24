import Foundation
import Synchronization
import Testing
@testable import Metrix

/// Staying signed in: renewing the token, and noticing when the session is over.
@MainActor
struct SessionTests {
    private nonisolated static let apps = #"{"apps":[]}"#
    private nonisolated static let refused = #"{"error":{"code":"unauthorized","message":"Invalid or expired session"}}"#

    private func account(_ host: String, age: TimeInterval, handler: @escaping StubProtocol.Handler) throws -> (AccountStore, CredentialStore) {
        let store = CredentialStore(service: "net.snowskeleton.metrix.tests.\(host)")
        let server = try #require(URL(string: "https://\(host)"))
        try store.save(Credentials(id: UUID(), server: server, email: "a@b.c", token: "old", rotatedAt: .now.addingTimeInterval(-age)))
        return (AccountStore(store: store, urlSession: StubProtocol.session(host: host, handler: handler)), store)
    }

    private nonisolated static func token(of request: URLRequest) -> String? {
        request.value(forHTTPHeaderField: "Authorization")
    }

    @Test func renewsADayOldTokenOnceForAllRequests() async throws {
        let used = Mutex<[String?]>([])
        let (account, store) = try account("renew.test", age: 90_000) { request in
            if request.url?.lastPathComponent == "refresh" { return (200, #"{"token":"new"}"#) }
            used.withLock { $0.append(Self.token(of: request)) }
            return (200, Self.apps)
        }
        defer { store.clear() }
        let client = try #require(account.client)
        async let first = client.apps()
        async let second = client.apps()
        _ = try await (first, second)
        #expect(used.withLock { $0 } == ["Bearer new", "Bearer new"])
        #expect(StubProtocol.requests(to: "renew.test").count { $0.hasSuffix("refresh") } == 1)
        #expect(store.load()?.token == "new")
    }

    @Test func leavesAFreshTokenAlone() async throws {
        let (account, store) = try account("fresh.test", age: 60) { _ in (200, Self.apps) }
        defer { store.clear() }
        _ = try await #require(account.client).apps()
        #expect(StubProtocol.requests(to: "fresh.test") == ["GET /api/v1/apps"])
    }

    /// A lost answer, or a server from before rotating sessions.
    @Test(arguments: [("lost.test", 502), ("older.test", 404)])
    func keepsTheOldTokenWhenRenewingFails(host: String, status: Int) async throws {
        let (account, store) = try account(host, age: 90_000) { request in
            if request.url?.lastPathComponent == "refresh" { return (status, #"{"error":{"code":"x","message":"x"}}"#) }
            return Self.token(of: request) == "Bearer old" ? (200, Self.apps) : (401, Self.refused)
        }
        defer { store.clear() }
        _ = try await #require(account.client).apps()
        _ = try await #require(account.client).apps()
        #expect(account.credentials != nil)
        #expect(store.load()?.token == "old")
    }

    @Test func asksToSignInAgainWhenTheSessionEnded() async throws {
        let (account, store) = try account("ended.test", age: 60) { _ in (401, Self.refused) }
        defer { store.clear() }
        await #expect(throws: APIError.self) { _ = try await #require(account.client).apps() }
        #expect(account.credentials == nil)
        #expect(account.expired?.email == "a@b.c")
        #expect(store.load() == nil)
    }

    /// A Wi-Fi login page can answer 401 too. That says nothing about the session.
    @Test func ignoresAStrangers401() async throws {
        let (account, store) = try account("proxy.test", age: 60) { _ in (401, "<html>Log in to the Wi-Fi</html>") }
        defer { store.clear() }
        await #expect(throws: APIError.notMetrix) { _ = try await #require(account.client).apps() }
        #expect(account.credentials != nil)
    }

    @Test func staysSignedInWhenSigningOutFails() async throws {
        let (account, store) = try account("offline.test", age: 60) { _ in (503, "") }
        defer { store.clear() }
        await #expect(throws: APIError.self) { try await account.signOut() }
        #expect(store.load() != nil)
        await account.forget()
        #expect(store.load() == nil)
    }
}
