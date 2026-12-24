import SwiftUI

struct DashboardView: View {
    @Environment(Workspace.self) private var workspace
    let app: MetrixApp
    @State private var loader = Loader<DashboardData>()
    @State private var refreshes = 0

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                ActiveFilters()
                if loader.value != nil, let message = loader.errorMessage {
                    ErrorBanner(message: message)
                }
                LoadedContent(loader: loader, retry: load) { data in
                    MetricTiles(metrics: data.metrics)
                    ActivityCard(data: data)
                }
                .opacity(loader.value != nil && loader.isLoading ? 0.5 : 1)
                BreakdownCard(app: app, refreshes: refreshes)
                Card {
                    NavigationLink("Event Properties", value: DashboardPage.properties)
                        .frame(maxWidth: .infinity, minHeight: 28, alignment: .leading)
                    Divider()
                    NavigationLink("Feature Flags", value: DashboardPage.flags)
                        .frame(maxWidth: .infinity, minHeight: 28, alignment: .leading)
                    Divider()
                    NavigationLink("Manage App", value: DashboardPage.manage)
                        .frame(maxWidth: .infinity, minHeight: 28, alignment: .leading)
                }
            }
            .padding()
            .frame(maxWidth: 900)
            .frame(maxWidth: .infinity)
        }
        .background(Color(.systemGroupedBackground))
        .appToolbar(app, subtitle: workspace.filters.subtitle)
        .toolbar {
            ToolbarItem(placement: .primaryAction) { FilterMenu() }
        }
        .navigationDestination(for: DashboardPage.self) { page in
            switch page {
            case .properties: PropertiesView(app: app)
            case .flags: FlagsView(app: app)
            case .manage: ManageAppView(app: app)
            case .members: MembersView(app: app)
            }
        }
        .task(id: workspace.filters) { await load() }
        .refreshable {
            refreshes += 1
            await load()
        }
    }

    private func load() async {
        let filters = workspace.filters
        let client = workspace.client
        await loader.load {
            let end = Date.now
            let query = filters.query(endingAt: end)
            async let metrics = client.metrics(app: app.id, query: query)
            async let stats = client.periodic(app: app.id, query: query)
            return try await DashboardData(
                metrics: metrics,
                stats: stats,
                range: filters.period.range(endingAt: end),
                granularity: filters.period.granularity
            )
        }
    }
}
