import Foundation

extension AppStats {
    /// Made-up numbers for the widget gallery.
    static func sample(for period: Period, now: Date = .now) -> AppStats {
        let range = period.range(endingAt: now)
        let shape = [52, 61, 48, 70, 66, 83, 91, 78]
        let stats = ChartSeries.buckets(in: range, granularity: period.granularity).enumerated().map { index, bucket in
            let value = shape[index % shape.count]
            return PeriodStat(period: bucket.ISO8601Format(), users: value / 2, sessions: value, events: value * 6)
        }
        let sessions = Double(stats.map(\.sessions).reduce(0, +))
        return AppStats(
            appID: "",
            appName: "My App",
            data: DashboardData(
                metrics: KeyMetricsComparison(
                    current: KeyMetrics(dailyUsers: 34, sessions: sessions, events: sessions * 6, durationSeconds: 95),
                    previous: KeyMetrics(dailyUsers: 30, sessions: sessions * 0.85, events: sessions * 5, durationSeconds: 102)
                ),
                stats: stats,
                range: range,
                granularity: period.granularity
            )
        )
    }
}
