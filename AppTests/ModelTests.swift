import Foundation
import Testing
@testable import Metrix

@MainActor
struct ModelTests {
    @Test func sendsOnlySupportedFilters() {
        var filters = Filters()
        filters.values = [.event: "purchase", .os: "iOS"]
        let query = filters.query(supporting: FilterKey.forErrors)
        #expect(query["osName"] == "iOS")
        #expect(query["eventName"] == nil)
    }

    @Test func comparesWithThePreviousPeriod() {
        #expect(Change(from: 0, to: 5) == .none)
        #expect(Change(from: 100, to: 100.1) == .same)
        #expect(Change(from: 100, to: 150) == .up(0.5))
        #expect(Change(from: 100, to: 75) == .down(0.25))
    }

    @Test func pagesUntilTheEndWithoutDuplicates() async {
        let loader = PagedLoader<TopValue>()
        await loader.start { offset in
            // The second page repeats an item, as happens when the list shifts between requests.
            let names = offset == 0 ? ["a", "b"] : ["b", "c"]
            return Page(items: names.map { TopValue(name: $0, value: 1) }, total: 4)
        }
        #expect(loader.hasMore)
        await loader.loadMore()
        #expect(loader.items?.map(\.name) == ["a", "b", "c"])
        #expect(!loader.hasMore)
    }

    @Test func storesCredentialsInTheKeychain() throws {
        let store = CredentialStore(service: "net.snowskeleton.metrix.tests")
        defer { store.clear() }
        let first = Credentials(id: UUID(), server: try #require(URL(string: "https://a.b")), email: "e", token: "t", rotatedAt: .now)
        var credentials = first
        try store.save(first)
        credentials.token = "t2"
        try store.save(credentials)
        #expect(store.load() == credentials)
        store.clear()
        #expect(store.load() == nil)
    }
}
