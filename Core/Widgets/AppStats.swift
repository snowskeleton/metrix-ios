/// One app's numbers for one period, as a widget shows and remembers them.
struct AppStats: Codable, Equatable, Sendable {
    let appID: String
    let appName: String
    let data: DashboardData
}
