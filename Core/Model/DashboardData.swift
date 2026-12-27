import Foundation

struct DashboardData: Codable, Equatable, Sendable {
    let metrics: KeyMetricsComparison
    let stats: [PeriodStat]
    let range: DateInterval
    let granularity: Granularity
}
