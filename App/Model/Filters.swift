import Foundation

struct Filters: Equatable, Sendable {
    var period = Period.week
    var buildMode = BuildMode.release
    var values: [FilterKey: String] = [:]

    /// The filters as query parameters, limited to the dimensions an endpoint supports.
    func query(supporting keys: [FilterKey] = FilterKey.allCases, endingAt end: Date = .now) -> [String: String] {
        let range = period.range(endingAt: end)
        var query = [
            "buildMode": buildMode.rawValue,
            "startDate": range.start.ISO8601Format(),
            "endDate": range.end.ISO8601Format(),
            "granularity": period.granularity.rawValue,
        ]
        for key in keys {
            query[key.rawValue] = values[key]
        }
        return query
    }
}
