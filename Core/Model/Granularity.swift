import Foundation

enum Granularity: String, Codable, Sendable {
    case hour, day, month

    var component: Calendar.Component {
        switch self {
        case .hour: .hour
        case .day: .day
        case .month: .month
        }
    }
}
