import Foundation
import Synchronization
import Testing
@testable import Metrix

/// What the widgets load, and what they do to the app's sign-in: nothing.
struct StatsLoaderTests {
    private static let refused = #"{"error":{"code":"unauthorized","message":"Invalid or expired session"}}"#

    private static func answer(_ request: URLRequest) -> (status: Int, body: String) {
        let metrics = #"{"dailyUsers":1,"sessions":2,"events":3,"durationSeconds":4}"#
        return switch request.url?.lastPathComponent {
        case "apps": (200, #"{"apps":[{"id":"a","name":"Empty","appKey":"k","hasEvents":false},{"id":"b","name":"Busy","appKey":"k","hasEvents":true}]}"#)
        case "metrics": (200, #"{"current":\#(metrics),"previous":\#(metrics)}"#)
        default: (200, "[]")
        }
    }

    private func loader(_ host: String, handler: @escaping StubProtocol.Handler) throws -> StatsLoader {
        let store = CredentialStore(service: "net.snowskeleton.metrix.tests.\(host)")
        let server = try #require(URL(string: "https://\(host)"))
        try store.save(Credentials(id: UUID(), server: server, email: "a@b.c", token: "old", rotatedAt: .distantPast))
        let defaults = try #require(UserDefaults(suiteName: host))
        defaults.removePersistentDomain(forName: host)
        return StatsLoader(store: store, urlSession: StubProtocol.session(host: host, handler: handler), defaults: defaults)
    }

    @Test func picksAnAppWithEventsAndNeverRenewsTheToken() async throws {
        let loader = try loader("widget.test", handler: Self.answer)
        defer { loader.store.clear() }
        guard case .stats(let stats, isOutdated: false) = await loader.load(appID: nil, period: .week) else {
            Issue.record("No stats")
            return
        }
        #expect(stats.appName == "Busy")
        #expect(!StubProtocol.requests(to: "widget.test").contains { $0.hasSuffix("refresh") })
        #expect(await loader.load(appID: "gone", period: .week) == .appNotFound)
    }

    @Test func keepsTheLastNumbersUntilSigningOut() async throws {
        let isDown = Mutex(false)
        let loader = try loader("widget-down.test") { isDown.withLock { $0 } ? (503, "") : Self.answer($0) }
        defer { loader.store.clear() }
        guard case .stats(let stats, _) = await loader.load(appID: "b", period: .week) else {
            Issue.record("No stats")
            return
        }
        isDown.withLock { $0 = true }
        #expect(await loader.load(appID: "b", period: .week) == .stats(stats, isOutdated: true))
        #expect(await loader.load(appID: "a", period: .week) == .unavailable)
        loader.store.clear()
        #expect(await loader.load(appID: "b", period: .week) == .signedOut)
        #expect(!loader.defaults.dictionaryRepresentation().keys.contains { $0.hasPrefix("stats.") })
    }

    @Test func followsTheAppToANewToken() async throws {
        let store = CredentialStore(service: "net.snowskeleton.metrix.tests.widget-new.test")
        let loader = try loader("widget-new.test") { request in
            if request.value(forHTTPHeaderField: "Authorization") == "Bearer new" { return Self.answer(request) }
            // The app renews the token while this request is on its way.
            if var credentials = store.load() {
                credentials.token = "new"
                try? store.save(credentials)
            }
            return (401, Self.refused)
        }
        defer { store.clear() }
        guard case .stats = await loader.load(appID: "b", period: .week) else {
            Issue.record("No stats")
            return
        }
    }

    @Test func linksToTheSameNumbers() throws {
        let link = StatsLink(appID: "a&b/c", period: .quarter)
        #expect(StatsLink(try #require(link.url)) == link)
    }
}
