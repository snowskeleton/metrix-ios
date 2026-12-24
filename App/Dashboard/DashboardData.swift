import Foundation

struct DashboardData: Sendable {
    let metrics: KeyMetricsComparison
    let stats: [PeriodStat]
    let range: DateInterval
    let granularity: Granularity
}
