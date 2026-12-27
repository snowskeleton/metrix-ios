import SwiftUI

/// The tabs for one app. Switching apps starts each tab over, so no screen shows another app's data.
struct MainTabs: View {
    let app: MetrixApp
    @Environment(Workspace.self) private var workspace

    var body: some View {
        @Bindable var workspace = workspace
        TabView(selection: $workspace.tab) {
            Tab("Dashboard", systemImage: "chart.bar.xaxis", value: .dashboard) {
                NavigationStack { DashboardView(app: app) }
                    .id(app.id)
            }
            Tab("Live", systemImage: "dot.radiowaves.left.and.right", value: .live) {
                NavigationStack { LiveView(app: app) }
                    .id(app.id)
            }
            Tab("Sessions", systemImage: "person.2", value: .sessions) {
                NavigationStack { SessionsView(app: app) }
                    .id(app.id)
            }
            Tab("Errors", systemImage: "exclamationmark.triangle", value: .errors) {
                NavigationStack { ErrorsView(app: app) }
                    .id(app.id)
            }
        }
        .tabViewStyle(.sidebarAdaptable)
    }
}
