/// The signed-in user's permissions.
struct Me: Decodable, Equatable, Sendable {
    struct Access: Decodable, Equatable, Sendable {
        let id: String
        let permissions: [String]
    }

    let globalPermissions: [String]
    let apps: [Access]
}
