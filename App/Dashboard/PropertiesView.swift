import SwiftUI

/// The custom properties the app attached to its events, under the dashboard's filters.
struct PropertiesView: View {
    @Environment(Workspace.self) private var workspace
    let app: MetrixApp
    @State private var loader = Loader<EventProperties>()

    var body: some View {
        LoadedContent(loader: loader, retry: load) { properties in
            List {
                ActiveFilters()
                ForEach(groups(in: properties)) { group in
                    Section(group.key) {
                        ForEach(group.values, id: \.self) { property in
                            LabeledContent(property.value.isEmpty ? "(empty)" : property.value, value: property.events.metricText)
                        }
                        if group.hiddenCount > 0 {
                            Text("\(group.hiddenCount) more values")
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                ForEach(properties.numerics) { property in
                    Section(property.key) {
                        LabeledContent("Median", value: property.median.metricText)
                        LabeledContent("Range", value: "\(property.min.metricText) to \(property.max.metricText)")
                        LabeledContent("Sum", value: property.sum.metricText)
                        LabeledContent("Events", value: property.events.metricText)
                    }
                }
            }
            .overlay {
                if properties.strings.isEmpty, properties.numerics.isEmpty {
                    ContentUnavailableView("No Properties", systemImage: "tag", description: Text("No event in this period had custom properties."))
                }
            }
        }
        .navigationTitle("Event Properties")
        .navigationSubtitle(workspace.filters.subtitle)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) { FilterMenu() }
        }
        .task(id: workspace.filters) { await load() }
        .refreshable { await load() }
    }

    private func groups(in properties: EventProperties) -> [PropertyGroup] {
        Dictionary(grouping: properties.strings, by: \.key)
            .map { PropertyGroup(key: $0.key, all: $0.value) }
            .sorted { $0.key.localizedStandardCompare($1.key) == .orderedAscending }
    }

    private func load() async {
        let client = workspace.client
        let query = workspace.filters.query()
        await loader.load { try await client.properties(app: app.id, query: query) }
    }
}
