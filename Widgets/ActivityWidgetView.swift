import SwiftUI
import WidgetKit

struct ActivityWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let stats: AppStats
    let isOutdated: Bool
    let configuration: ActivityIntent

    var body: some View {
        switch family {
        case .accessoryInline:
            Text("\(value) \(metric.totalTitle)")
        case .accessoryRectangular:
            VStack(alignment: .leading, spacing: 0) {
                Text(stats.appName)
                    .font(.headline)
                    .lineLimit(1)
                    .widgetAccentable()
                Text("\(value) \(metric.totalTitle)")
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                WidgetChart(data: stats.data, metric: metric)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        case .systemMedium:
            VStack(alignment: .leading, spacing: 8) {
                header
                HStack(alignment: .top, spacing: 16) {
                    number
                        .fixedSize(horizontal: true, vertical: false)
                    WidgetChart(data: stats.data, metric: metric, showsAxes: true)
                }
                .frame(maxHeight: .infinity)
            }
        default:
            VStack(alignment: .leading, spacing: 8) {
                header
                number
                WidgetChart(data: stats.data, metric: metric)
            }
        }
    }

    private var header: some View {
        WidgetHeader(appName: stats.appName, period: configuration.period, isOutdated: isOutdated)
    }

    private var number: some View {
        WidgetNumber(
            title: metric.totalTitle,
            value: value,
            change: Change(from: metric.total(in: stats.data.metrics.previous), to: metric.total(in: stats.data.metrics.current))
        )
    }

    private var metric: ChartMetric { configuration.metric }

    private var value: String { metric.total(in: stats.data.metrics.current).metricText }
}
