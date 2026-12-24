struct KeyMetrics: Decodable, Equatable, Sendable {
    let dailyUsers: Double
    let sessions: Double
    let events: Double
    /// Median session length.
    let durationSeconds: Double
}
