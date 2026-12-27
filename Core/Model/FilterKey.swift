/// A dimension the stats can be narrowed by. The raw value is the API's query parameter.
enum FilterKey: String, CaseIterable, Identifiable, Sendable {
    case country = "countryCode"
    case os = "osName"
    case osVersion
    case device = "deviceModel"
    case event = "eventName"
    case appVersion

    var id: Self { self }

    var title: String {
        switch self {
        case .country: "Country"
        case .os: "OS"
        case .osVersion: "OS Version"
        case .device: "Device"
        case .event: "Event"
        case .appVersion: "Version"
        }
    }

    /// The dimensions the server's session list can filter by. It ignores the others.
    static let forSessions: [FilterKey] = [.country, .os, .appVersion]
    /// The dimensions the server's error list can filter by.
    static let forErrors: [FilterKey] = [.os, .appVersion]
}
