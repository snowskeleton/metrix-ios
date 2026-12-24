/// A breakdown the server can rank. The raw value is its name in the API path.
enum Dimension: String, CaseIterable, Identifiable, Sendable {
    case events
    case countries
    case regions
    case operatingSystems = "operating-systems"
    case osVersions = "os-versions"
    case devices
    case appVersions = "app-versions"
    case builds = "build-numbers"

    var id: Self { self }

    var title: String {
        switch self {
        case .events: "Events"
        case .countries: "Countries"
        case .regions: "Regions"
        case .operatingSystems: "Operating Systems"
        case .osVersions: "OS Versions"
        case .devices: "Devices"
        case .appVersions: "App Versions"
        case .builds: "Builds"
        }
    }

    /// What tapping a row filters by, for the breakdowns the API can filter on.
    var filterKey: FilterKey? {
        switch self {
        case .events: .event
        case .countries: .country
        case .operatingSystems: .os
        case .osVersions: .osVersion
        case .devices: .device
        case .appVersions: .appVersion
        case .regions, .builds: nil
        }
    }

    func label(for name: String) -> String {
        if self == .countries { return Country.label(name) }
        return name.isEmpty ? "Unknown" : name
    }
}
