/// One text property's most common values.
struct PropertyGroup: Identifiable {
    private static let limit = 10

    let key: String
    let values: [TextProperty]
    let hiddenCount: Int

    var id: String { key }

    /// `all` comes from the server, most common value first.
    init(key: String, all: [TextProperty]) {
        self.key = key
        values = Array(all.prefix(Self.limit))
        hiddenCount = max(0, all.count - Self.limit)
    }
}
