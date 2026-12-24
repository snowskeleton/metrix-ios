import Charts
import SwiftUI

/// Bars over time. Touching the chart shows a bar's exact value.
struct ActivityChart: View {
    let points: [ChartPoint]
    let metric: ChartMetric
    let granularity: Granularity
    @State private var selectedDate: Date?

    var body: some View {
        VStack(alignment: .leading) {
            Text(caption)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .monospacedDigit()
            Chart(points) { point in
                BarMark(
                    x: .value("Time", point.date, unit: granularity.component),
                    y: .value(metric.rawValue, point.value)
                )
                .clipShape(.rect(topLeadingRadius: 3, topTrailingRadius: 3))
                .foregroundStyle(Color.accentColor)
                .opacity(selected == nil || selected == point ? 1 : 0.4)
            }
            .chartXSelection(value: $selectedDate)
            .chartYAxis {
                AxisMarks(values: .automatic(desiredCount: 4)) { value in
                    AxisGridLine()
                    AxisValueLabel {
                        if let number = value.as(Double.self) { Text(number.metricText) }
                    }
                }
            }
            .frame(height: 220)
        }
    }

    private var selected: ChartPoint? {
        guard let selectedDate else { return nil }
        return points.last { $0.date <= selectedDate }
    }

    private var caption: String {
        guard let selected else {
            // Summing users per bucket would count the same person many times, so it's the peak that's shown.
            let peak = points.max { $0.value < $1.value }
            guard let peak else { return "" }
            return "Peak: \(peak.value.metricText) · \(label(for: peak.date))"
        }
        return "\(selected.value.formatted()) \(metric.rawValue.lowercased()) · \(label(for: selected.date))"
    }

    private func label(for date: Date) -> String {
        switch granularity {
        case .hour: date.formatted(.dateTime.weekday().hour())
        case .day: date.formatted(.dateTime.weekday().month().day())
        case .month: date.formatted(.dateTime.month(.wide).year())
        }
    }
}
