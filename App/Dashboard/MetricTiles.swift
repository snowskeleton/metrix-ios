import SwiftUI

struct MetricTiles: View {
    let metrics: KeyMetricsComparison

    var body: some View {
        let current = metrics.current
        let previous = metrics.previous
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 150), spacing: 16)], spacing: 16) {
            MetricTile(title: "Daily Users", value: current.dailyUsers.metricText, current: current.dailyUsers, previous: previous.dailyUsers)
            MetricTile(title: "Sessions", value: current.sessions.metricText, current: current.sessions, previous: previous.sessions)
            MetricTile(title: "Events", value: current.events.metricText, current: current.events, previous: previous.events)
            MetricTile(title: "Median Session", value: current.durationSeconds.durationText, current: current.durationSeconds, previous: previous.durationSeconds)
        }
    }
}
