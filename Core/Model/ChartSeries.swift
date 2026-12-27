import Foundation

/// Turns the server's buckets into evenly spaced chart points, with zeros where nothing happened.
enum ChartSeries {
    static func points(
        from stats: [PeriodStat],
        metric: ChartMetric,
        range: DateInterval,
        granularity: Granularity,
        displayCalendar: Calendar = .current
    ) -> [ChartPoint] {
        var utc = Calendar(identifier: .gregorian)
        utc.timeZone = .gmt

        var values: [Date: Int] = [:]
        for stat in stats {
            guard let date = try? Date(stat.period, strategy: .iso8601) else { continue }
            values[date] = metric.value(in: stat)
        }

        return buckets(in: range, granularity: granularity).map { bucket in
            ChartPoint(
                date: displayDate(for: bucket, granularity: granularity, utc: utc, display: displayCalendar),
                value: values[bucket] ?? 0
            )
        }
    }

    /// The start of every bucket in a range, in UTC like the server's.
    static func buckets(in range: DateInterval, granularity: Granularity) -> [Date] {
        var utc = Calendar(identifier: .gregorian)
        utc.timeZone = .gmt
        var buckets: [Date] = []
        var bucket = utc.dateInterval(of: granularity.component, for: range.start)?.start ?? range.start
        while bucket <= range.end {
            buckets.append(bucket)
            guard let next = utc.date(byAdding: granularity.component, value: 1, to: bucket) else { break }
            bucket = next
        }
        return buckets
    }

    /// The server's days and months are UTC. Midnight UTC is still the day before in America, so a day is moved to
    /// the same calendar date here, or every label would be a day off. Hours are real moments and stay as they are.
    private static func displayDate(for bucket: Date, granularity: Granularity, utc: Calendar, display: Calendar) -> Date {
        guard granularity != .hour else { return bucket }
        var local = Calendar(identifier: .gregorian)
        local.timeZone = display.timeZone
        return local.date(from: utc.dateComponents([.year, .month, .day], from: bucket)) ?? bucket
    }
}
