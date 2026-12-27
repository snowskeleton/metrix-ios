import Foundation

/// The same periods the web dashboard offers, so the numbers match.
enum Period: String, CaseIterable, Identifiable, Sendable {
    case day = "Last 24 Hours"
    case week = "Last 7 Days"
    case month = "Last 30 Days"
    case quarter = "Last 90 Days"
    case year = "Last 12 Months"

    var id: Self { self }

    var granularity: Granularity {
        switch self {
        case .day: .hour
        case .week, .month, .quarter: .day
        case .year: .month
        }
    }

    /// For where there's no room for the full name.
    var shortTitle: String {
        switch self {
        case .day: "24h"
        case .week: "7d"
        case .month: "30d"
        case .quarter: "90d"
        case .year: "12mo"
        }
    }

    private var days: Double {
        switch self {
        case .day: 1
        case .week: 7
        case .month: 30
        case .quarter: 90
        case .year: 365
        }
    }

    func range(endingAt end: Date) -> DateInterval {
        DateInterval(start: end.addingTimeInterval(-days * 86_400), end: end)
    }
}
