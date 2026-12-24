import Foundation
import Testing
@testable import Metrix

struct ChartSeriesTests {
    @Test func fillsGapsAndKeepsTheServersDates() throws {
        var denver = Calendar(identifier: .gregorian)
        denver.timeZone = try #require(TimeZone(identifier: "America/Denver"))
        let end = try Date("2026-12-24T18:00:00Z", strategy: .iso8601)
        let points = ChartSeries.points(
            from: [
                PeriodStat(period: "2026-12-22T00:00:00Z", users: 1, sessions: 3, events: 9),
                PeriodStat(period: "2026-12-24T00:00:00Z", users: 1, sessions: 5, events: 9),
            ],
            metric: .sessions,
            range: DateInterval(start: end.addingTimeInterval(-3 * 86_400), end: end),
            granularity: .day,
            displayCalendar: denver
        )
        #expect(points.map(\.value) == [0, 3, 0, 5])
        #expect(points.map { denver.component(.day, from: $0.date) } == [21, 22, 23, 24])
    }

    @Test func keepsHoursAsMoments() throws {
        let end = try Date("2026-12-24T18:30:00Z", strategy: .iso8601)
        let points = ChartSeries.points(
            from: [PeriodStat(period: "2026-12-24T18:00:00Z", users: 2, sessions: 0, events: 0)],
            metric: .users,
            range: DateInterval(start: end.addingTimeInterval(-7_200), end: end),
            granularity: .hour
        )
        #expect(points.map(\.value) == [0, 0, 2])
        #expect(points.last?.date == (try Date("2026-12-24T18:00:00Z", strategy: .iso8601)))
    }
}
