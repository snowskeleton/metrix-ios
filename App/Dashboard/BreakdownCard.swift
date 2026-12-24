import SwiftUI

/// The top values of one dimension. Tapping a row filters the dashboard by it, where the API allows that.
struct BreakdownCard: View {
    @Environment(Workspace.self) private var workspace
    let app: MetrixApp
    /// Changes when the dashboard is pulled to refresh.
    let refreshes: Int
    @State private var dimension = Dimension.events
    @State private var loader = Loader<Breakdown>()

    var body: some View {
        Card {
            HStack {
                Text("Top").font(.headline)
                Picker("Breakdown", selection: $dimension) {
                    ForEach(Dimension.allCases) { Text($0.title).tag($0) }
                }
                .labelsHidden()
                Spacer()
                Text(dimension == .events ? "Events" : "Sessions")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            LoadedContent(loader: loader, retry: load) { breakdown in
                if breakdown.values.isEmpty {
                    Text("Nothing in this period.")
                        .foregroundStyle(.secondary)
                } else {
                    let largest = breakdown.values.map(\.value).max() ?? 1
                    ForEach(breakdown.values) { value in
                        BreakdownRow(
                            label: breakdown.dimension.label(for: value.name),
                            value: value.value,
                            share: Double(value.value) / Double(max(largest, 1)),
                            action: action(for: value, in: breakdown.dimension)
                        )
                    }
                }
            }
            .opacity(loader.value != nil && loader.isLoading ? 0.5 : 1)
        }
        .task(id: BreakdownRequest(filters: workspace.filters, dimension: dimension, refreshes: refreshes)) { await load() }
    }

    private func action(for value: TopValue, in dimension: Dimension) -> (() -> Void)? {
        guard let key = dimension.filterKey, !value.name.isEmpty, workspace.filters.values[key] != value.name else { return nil }
        return { workspace.filters.values[key] = value.name }
    }

    private func load() async {
        let query = workspace.filters.query()
        let client = workspace.client
        let dimension = dimension
        await loader.load {
            Breakdown(dimension: dimension, values: try await client.top(dimension, app: app.id, limit: 10, query: query))
        }
    }
}
