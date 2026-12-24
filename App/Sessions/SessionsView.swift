import SwiftUI

struct SessionsView: View {
    @Environment(Workspace.self) private var workspace
    let app: MetrixApp
    @State private var loader = PagedLoader<Session>()

    var body: some View {
        PagedList(loader: loader, retry: load, noun: "Sessions", icon: "person.2.slash") { session in
            NavigationLink(value: SessionLink(id: session.id)) {
                SessionRow(session: session)
            }
        } header: {
            ActiveFilters(keys: FilterKey.forSessions)
        }
        .appToolbar(app, subtitle: workspace.filters.subtitle)
        .toolbar {
            ToolbarItem(placement: .primaryAction) { FilterMenu() }
        }
        .navigationDestination(for: SessionLink.self) { SessionDetailView(app: app, link: $0) }
        .task(id: workspace.filters) { await load() }
        .refreshable { await load() }
    }

    private func load() async {
        let client = workspace.client
        let query = workspace.filters.query(supporting: FilterKey.forSessions)
        await loader.start { try await client.sessions(app: app.id, offset: $0, query: query) }
    }
}
