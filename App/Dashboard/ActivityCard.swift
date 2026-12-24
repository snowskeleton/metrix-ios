import SwiftUI

struct ActivityCard: View {
    let data: DashboardData
    @State private var metric = ChartMetric.sessions

    var body: some View {
        Card {
            Picker("Metric", selection: $metric) {
                ForEach(ChartMetric.allCases) { Text($0.rawValue).tag($0) }
            }
            .pickerStyle(.segmented)
            if data.stats.isEmpty {
                ContentUnavailableView("No Events", systemImage: "chart.bar", description: Text("Nothing was recorded in this period."))
            } else {
                ActivityChart(
                    points: ChartSeries.points(from: data.stats, metric: metric, range: data.range, granularity: data.granularity),
                    metric: metric,
                    granularity: data.granularity
                )
            }
        }
    }
}
