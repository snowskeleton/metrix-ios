import SwiftUI
import WidgetKit

/// Shows a widget's numbers, or why there are none.
struct StatsContent<Configuration: StatsConfiguration & Sendable, Content: View>: View {
    let entry: StatsEntry<Configuration>
    @ViewBuilder let content: (AppStats, _ isOutdated: Bool) -> Content

    var body: some View {
        Group {
            switch entry.result {
            case .stats(let stats, let isOutdated):
                content(stats, isOutdated)
                    .widgetURL(StatsLink(appID: stats.appID, period: entry.configuration.period).url)
            case .signedOut:
                Label("Sign In", systemImage: "person.crop.circle")
            case .noApps:
                Label("No Apps", systemImage: "square.stack.3d.up.slash")
            case .appNotFound:
                Label("App Not Found", systemImage: "questionmark.app")
            case .unavailable:
                Label("Can't Connect", systemImage: "wifi.exclamationmark")
            }
        }
        .containerBackground(.background, for: .widget)
    }
}
