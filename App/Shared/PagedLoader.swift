import Foundation
import Observation

/// A list that loads page by page as it's scrolled.
@Observable @MainActor
final class PagedLoader<Item: Identifiable & Sendable> where Item.ID: Sendable {
    typealias Fetch = (_ offset: Int) async throws -> Page<Item>

    private(set) var items: [Item]?
    private(set) var total = 0
    private(set) var errorMessage: String?
    private(set) var isLoadingMore = false
    private(set) var hasMore = false
    @ObservationIgnored private var fetch: Fetch?
    @ObservationIgnored private var offset = 0
    @ObservationIgnored private var generation = 0

    /// Loads the first page. `fetch` is kept for the next ones, so it should have a fixed end date:
    /// new items arriving meanwhile would otherwise shift every page.
    func start(_ fetch: @escaping Fetch) async {
        generation += 1
        let current = generation
        do {
            let page = try await fetch(0)
            guard current == generation, !Task.isCancelled else { return }
            self.fetch = fetch
            items = page.items
            total = page.total
            offset = page.items.count
            hasMore = !page.items.isEmpty && offset < page.total
            isLoadingMore = false
            errorMessage = nil
        } catch {
            report(error, generation: current)
        }
    }

    func loadMore() async {
        guard let fetch, hasMore, !isLoadingMore else { return }
        let current = generation
        isLoadingMore = true
        defer { if current == generation { isLoadingMore = false } }
        do {
            let page = try await fetch(offset)
            guard current == generation, !Task.isCancelled else { return }
            let known = Set(items?.map(\.id) ?? [])
            items?.append(contentsOf: page.items.filter { !known.contains($0.id) })
            offset += page.items.count
            hasMore = !page.items.isEmpty && offset < page.total
            errorMessage = nil
        } catch {
            report(error, generation: current)
        }
    }

    private func report(_ error: Error, generation current: Int) {
        guard current == generation, !Task.isCancelled, (error as? URLError)?.code != .cancelled, !(error is CancellationError) else { return }
        errorMessage = error.localizedDescription
    }
}
