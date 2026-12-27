extension ChartMetric {
    /// The dashboard's name for this metric's number over a whole period.
    var totalTitle: String {
        switch self {
        case .users: "Daily Users"
        case .sessions, .events: rawValue
        }
    }

    func total(in metrics: KeyMetrics) -> Double {
        switch self {
        case .users: metrics.dailyUsers
        case .sessions: metrics.sessions
        case .events: metrics.events
        }
    }
}
