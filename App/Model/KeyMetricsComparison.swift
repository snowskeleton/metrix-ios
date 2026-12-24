struct KeyMetricsComparison: Decodable, Equatable, Sendable {
    let current: KeyMetrics
    let previous: KeyMetrics
}
