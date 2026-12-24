import Testing
@testable import Metrix

struct ServerAddressTests {
    @Test(arguments: [
        ("metrics.example.com", "https://metrics.example.com"),
        ("  https://Metrics.example.com/ ", "https://metrics.example.com"),
        ("https://metrics.example.com/#/apps/app_1/live", "https://metrics.example.com"),
        ("http://localhost:8787", "http://localhost:8787"),
        ("localhost:8787", "https://localhost:8787"),
    ])
    func parses(input: String, expected: String) {
        #expect(ServerAddress.parse(input)?.absoluteString == expected)
    }

    @Test(arguments: ["", "   ", "ftp://example.com", "https://"])
    func rejects(input: String) {
        #expect(ServerAddress.parse(input) == nil)
    }
}
