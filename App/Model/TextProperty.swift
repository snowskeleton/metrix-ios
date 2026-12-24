/// How many events carried one value of a text property.
struct TextProperty: Decodable, Hashable, Sendable {
    let key: String
    let value: String
    let events: Int
}
