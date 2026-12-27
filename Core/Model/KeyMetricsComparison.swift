struct KeyMetricsComparison: Codable, Equatable, Sendable {
    let current: KeyMetrics
    let previous: KeyMetrics
}
