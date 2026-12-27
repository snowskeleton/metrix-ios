struct FeatureFlag: Decodable, Identifiable, Equatable, Sendable {
    let key: String
    let value: String
    let updatedAt: Double

    var id: String { key }
}
