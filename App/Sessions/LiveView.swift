import SwiftUI

/// Who has been active in the last hour, refreshed every 10 seconds while on screen.
struct LiveView: View {
    @Environment(Workspace.self) private var workspace
    @Environment(\.scenePhase) private var scenePhase
    let app: MetrixApp
    @State private var loader = Loader<LiveData>()

    var body: some View {
        LoadedContent(loader: loader, retry: load) { data in
            List {
                if let message = loader.errorMessage {
                    ErrorBanner(message: message)
                }
                Section {
                    VStack(alignment: .leading) {
                        Text(data.users, format: .number)
                            .font(.largeTitle.bold())
                            .contentTransition(.numericText())
                        Text(data.users == 1 ? "active user in the last hour" : "active users in the last hour")
                            .foregroundStyle(.secondary)
                    }
                    .accessibilityElement(children: .combine)
                    ForEach(data.locations) { location in
                        LabeledContent {
                            Text(location.users, format: .number)
                        } label: {
                            Text("\(Country.flag(location.countryCode)) \(Country.place(code: location.countryCode, region: location.regionName))")
                        }
                    }
                }
                Section("Recent Sessions") {
                    if data.sessions.isEmpty {
                        Text("None in the last hour.")
                            .foregroundStyle(.secondary)
                    }
                    ForEach(data.sessions) { session in
                        NavigationLink(value: SessionLink(id: session.id)) {
                            SessionRow(session: session)
                        }
                    }
                }
            }
        }
        .appToolbar(app, subtitle: workspace.filters.buildMode == .debug ? "Last Hour · Debug" : "Last Hour")
        .toolbar {
            ToolbarItem(placement: .primaryAction) { FilterMenu(showsPeriod: false) }
        }
        .navigationDestination(for: SessionLink.self) { SessionDetailView(app: app, link: $0) }
        .task(id: LiveRequest(buildMode: workspace.filters.buildMode, isActive: scenePhase == .active)) { await keepLoading() }
        .refreshable { await load() }
    }

    private func keepLoading() async {
        guard scenePhase == .active else { return }
        while !Task.isCancelled {
            await load()
            try? await Task.sleep(for: .seconds(10))
        }
    }

    private func load() async {
        let client = workspace.client
        let query = ["buildMode": workspace.filters.buildMode.rawValue]
        await loader.load {
            async let locations = client.liveGeo(app: app.id, query: query)
            async let sessions = client.sessions(app: app.id, query: query)
            return try await LiveData(locations: locations, sessions: sessions.items)
        }
    }
}
