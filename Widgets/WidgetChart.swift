import Charts
import SwiftUI
import WidgetKit

struct WidgetChart: View {
    let data: DashboardData
    let metric: ChartMetric
    var showsAxes = false

    var body: some View {
        Chart(ChartSeries.points(from: data.stats, metric: metric, range: data.range, granularity: data.granularity)) { point in
            BarMark(
                x: .value("Time", point.date, unit: data.granularity.component),
                y: .value(metric.rawValue, point.value)
            )
            .clipShape(.rect(topLeadingRadius: 2, topTrailingRadius: 2))
            // `Color.accentColor` is always the system blue in a widget.
            .foregroundStyle(Color(.accent))
        }
        .chartXAxis(showsAxes ? .automatic : .hidden)
        .chartYAxis {
            if showsAxes {
                AxisMarks(values: .automatic(desiredCount: 3)) { value in
                    AxisGridLine()
                    AxisValueLabel {
                        if let number = value.as(Double.self) { Text(number.metricText) }
                    }
                }
            }
        }
        .widgetAccentable()
        .accessibilityHidden(!showsAxes)
    }
}
