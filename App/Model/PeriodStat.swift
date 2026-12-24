/// Totals for one hour, day or month. The server leaves out the ones without events.
struct PeriodStat: Decodable, Equatable, Sendable {
    /// Start of the bucket in UTC, such as `2026-12-24T00:00:00Z`.
    let period: String
    let users: Int
    let sessions: Int
    let events: Int
}
