struct Session: Decodable, Identifiable, Hashable, Sendable {
    let id: String
    /// Epoch milliseconds, like every time in the API.
    let startedAt: Double
    let lastAt: Double
    let durationSeconds: Double
    let eventsCount: Int
    let appVersion: String
    let countryCode: String
    let regionName: String
    let osName: String
    let osVersion: String
    let deviceModel: String
}
