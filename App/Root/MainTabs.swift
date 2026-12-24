import SwiftUI

/// The tabs for one app. Switching apps starts each tab over, so no screen shows another app's data.
struct MainTabs: View {
    let app: MetrixApp
    @State private var selection = MainTab.dashboard

    var body: some View {
        TabView(selection: $selection) {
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
