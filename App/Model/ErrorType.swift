struct ErrorType: Decodable, Identifiable, Equatable, Sendable {
    let type: String
    let count: Int

    var id: String { type }
}
