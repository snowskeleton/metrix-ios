import Foundation
import Testing
@testable import Metrix

/// Renews a session on a real server. Runs only when one is given, like the UI test.
@MainActor
struct LiveServerTests {
    private nonisolated static let environment = ProcessInfo.processInfo.environment

    @Test(.enabled(if: environment["METRIX_TEST_SERVER"] != nil))
    func rotatesTheToken() async throws {
        let store = CredentialStore(service: "net.snowskeleton.metrix.tests.live")
        defer { store.clear() }
        let server = try #require(ServerAddress.parse(Self.environment["METRIX_TEST_SERVER"] ?? ""))
        try await AccountStore(store: store).signIn(
            server: server,
            email: Self.environment["METRIX_TEST_EMAIL"] ?? "",
            password: Self.environment["METRIX_TEST_PASSWORD"] ?? ""
        )
        var saved = try #require(store.load())
        let original = saved.token
        for _ in 1...3 {
            // Pretend a day has passed.
            saved.rotatedAt = .distantPast
            try store.save(saved)
            let account = AccountStore(store: store)
            _ = try await #require(account.client).me()
            let renewed = try #require(store.load())
            #expect(renewed.token != saved.token)
            saved = renewed
        }
        #expect(saved.token != original)
        let account = AccountStore(store: store)
        let client = try #require(account.client)
        try await account.signOut()
        await #expect(throws: APIError.self) { _ = try await client.me() }
    }
}
