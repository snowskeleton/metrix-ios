import SwiftUI
import WidgetKit

/// One metric with its chart.
struct ActivityWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: "Activity", intent: ActivityIntent.self, provider: StatsProvider<ActivityIntent>()) { entry in
            StatsContent(entry: entry) { ActivityWidgetView(stats: $0, isOutdated: $1, configuration: entry.configuration) }
        }
        .configurationDisplayName("Activity")
        .description("Track one metric.")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryRectangular, .accessoryInline])
    }
}
