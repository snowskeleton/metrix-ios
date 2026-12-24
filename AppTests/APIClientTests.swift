import Foundation
import Testing
@testable import Metrix

struct APIClientTests {
    private func client(_ host: String, status: Int, body: String) throws -> APIClient {
        APIClient(
            server: try #require(URL(string: "https://\(host)")),
            session: StubProtocol.session(host: host) { _ in (status, body) }
        )
    }

    @Test func encodesValuesAppsMadeUp() throws {
        let client = try client("encode.test", status: 200, body: "")
        let url = try client.url(["apps", "a", "sessions", "x/y?z"], query: ["eventName": "a+b & c", "osName": "iOS"])
        #expect(url.absoluteString == "https://encode.test/api/v1/apps/a/sessions/x%2Fy%3Fz?eventName=a%2Bb%20%26%20c&osName=iOS")
    }

    @Test func decodesASessionWithItsEvents() async throws {
        let client = try client("session.test", status: 200, body: """
        {"id":"s1","startedAt":1766600000000,"lastAt":1766600060000,"durationSeconds":60,"eventsCount":1,"appVersion":"1.0",
        "countryCode":"US","regionName":"Ohio","osName":"iOS","osVersion":"27.3","deviceModel":"iPhone",
        "events":[{"name":"purchase","ts":1766600000000,"stringProps":{"screen":"cart"},"numericProps":{"amount":2.5}}]}
        """)
        let detail = try await client.session(app: "a", id: "s1")
        #expect(detail.session.regionName == "Ohio")
        #expect(detail.events.first?.properties.map(\.key) == ["amount", "screen"])
    }
}
