import Foundation

struct SessionEvent: Decodable, Equatable, Sendable {
    let name: String
    let ts: Double
    let stringProps: [String: String]
    let numericProps: [String: Double]

    /// Every property as text, sorted by key.
    var properties: [(key: String, value: String)] {
        (stringProps.map { (key: $0.key, value: $0.value) } + numericProps.map { (key: $0.key, value: $0.value.formatted()) })
            .sorted { $0.key.localizedStandardCompare($1.key) == .orderedAscending }
    }
}
