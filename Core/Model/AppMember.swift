struct AppMember: Decodable, Identifiable, Equatable, Sendable {
    let userId: String
    let email: String
    let name: String
    let role: AppRole

    var id: String { userId }
}
