enum ChartMetric: String, CaseIterable, Identifiable {
    case users = "Users"
    case sessions = "Sessions"
    case events = "Events"

    var id: Self { self }

    func value(in stat: PeriodStat) -> Int {
        switch self {
        case .users: stat.users
        case .sessions: stat.sessions
        case .events: stat.events
        }
    }
}
