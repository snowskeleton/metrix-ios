/// One app whose metrics the server collects.
struct MetrixApp: Decodable, Identifiable, Hashable, Sendable {
    let id: String
    let name: String
    /// What the app's SDK sends to say which app its events belong to.
    let appKey: String
    let hasEvents: Bool
}
