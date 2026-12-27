import SwiftUI
import WidgetKit

struct OverviewWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let stats: AppStats
    let isOutdated: Bool
    let period: Period

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            WidgetHeader(appName: stats.appName, period: period, isOutdated: isOutdated)
            Grid(alignment: .leading, horizontalSpacing: 16, verticalSpacing: 10) {
                GridRow {
                    number("Daily Users", \.dailyUsers)
                    number("Sessions", \.sessions)
                }
                GridRow {
                    number("Events", \.events)
                    number("Median Session", \.durationSeconds, format: \.durationText)
                }
            }
            if family == .systemLarge {
                Text("Sessions")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                WidgetChart(data: stats.data, metric: .sessions, showsAxes: true)
            }
        }
        .frame(maxHeight: .infinity, alignment: .top)
    }

    private func number(_ title: String, _ metric: KeyPath<KeyMetrics, Double>, format: KeyPath<Double, String> = \.metricText) -> some View {
        let current = stats.data.metrics.current[keyPath: metric]
        let previous = stats.data.metrics.previous[keyPath: metric]
        return WidgetNumber(title: title, value: current[keyPath: format], change: Change(from: previous, to: current))
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}
