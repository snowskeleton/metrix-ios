import SwiftUI
import WidgetKit

/// The dashboard's four numbers.
struct OverviewWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: "Overview", intent: OverviewIntent.self, provider: StatsProvider<OverviewIntent>()) { entry in
            StatsContent(entry: entry) { OverviewWidgetView(stats: $0, isOutdated: $1, period: entry.configuration.period) }
        }
        .configurationDisplayName("Overview")
        .description("See every metric.")
        .supportedFamilies([.systemMedium, .systemLarge])
    }
}
