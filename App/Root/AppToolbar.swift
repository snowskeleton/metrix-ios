import SwiftUI

/// The toolbar every tab's first screen has: the app switcher as its title, and settings.
struct AppToolbar: ViewModifier {
    @Environment(Workspace.self) private var workspace
    let app: MetrixApp
    let subtitle: String
    @State private var isShowingSettings = false
    @State private var isCreatingApp = false

    func body(content: Content) -> some View {
        @Bindable var workspace = workspace
        content
            .navigationTitle(app.name)
            .navigationSubtitle(subtitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbarTitleMenu {
                Picker("App", selection: $workspace.selectedAppID) {
                    ForEach(workspace.apps ?? []) { app in
                        Text(app.name).tag(app.id as String?)
                    }
                }
                if workspace.canCreateApps {
                    Button("New App", systemImage: "plus", action: showNewApp)
                }
            }
            .newAppAlert(isPresented: $isCreatingApp)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Settings", systemImage: "gearshape", action: showSettings)
                }
            }
            .sheet(isPresented: $isShowingSettings) {
                SettingsView()
            }
    }

    private func showNewApp() {
        isCreatingApp = true
    }

    private func showSettings() {
        isShowingSettings = true
    }
}

extension View {
    func appToolbar(_ app: MetrixApp, subtitle: String) -> some View {
        modifier(AppToolbar(app: app, subtitle: subtitle))
    }
}
