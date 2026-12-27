import SwiftUI

/// Loads the list of apps, then shows the tabs for the chosen one.
struct SignedInView: View {
    let credentials: Credentials
    @State private var workspace: Workspace
    @State private var isShowingSettings = false
    @State private var isCreatingApp = false

    init(credentials: Credentials, client: APIClient) {
        self.credentials = credentials
        _workspace = State(initialValue: Workspace(client: client))
    }

    var body: some View {
        Group {
            if let app = workspace.selectedApp {
                MainTabs(app: app)
            } else if workspace.apps != nil {
                ContentUnavailableView {
                    Label("No Apps", systemImage: "square.stack.3d.up.slash")
                } description: {
                    Text("This account can't see any apps on \(credentials.server.host() ?? "the server").")
                } actions: {
                    if workspace.canCreateApps {
                        Button("New App", action: showNewApp)
                    }
                    Button("Try Again", action: reload)
                    Button("Settings", action: showSettings)
                }
            } else if let message = workspace.errorMessage {
                ContentUnavailableView {
                    Label("Can't Load Your Apps", systemImage: "wifi.exclamationmark")
                } description: {
                    Text(message)
                } actions: {
                    Button("Try Again", action: reload)
                    Button("Settings", action: showSettings)
                }
            } else {
                ProgressView()
            }
        }
        .newAppAlert(isPresented: $isCreatingApp)
        .environment(workspace)
        .task { await workspace.loadApps() }
        .onOpenURL { url in
            if let link = StatsLink(url) { workspace.open(link) }
        }
        .sheet(isPresented: $isShowingSettings) {
            SettingsView()
        }
    }

    private func reload() {
        Task { await workspace.loadApps() }
    }

    private func showNewApp() {
        isCreatingApp = true
    }

    private func showSettings() {
        isShowingSettings = true
    }
}
