struct EventProperties: Decodable, Equatable, Sendable {
    let strings: [TextProperty]
    let numerics: [NumericProperty]
}
