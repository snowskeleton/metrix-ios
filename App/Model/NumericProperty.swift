struct NumericProperty: Decodable, Identifiable, Equatable, Sendable {
    let key: String
    let events: Int
    let median: Double
    let min: Double
    let max: Double
    let sum: Double

    var id: String { key }
}
