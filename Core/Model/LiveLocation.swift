struct LiveLocation: Decodable, Identifiable, Equatable, Sendable {
    let countryCode: String
    let regionName: String
    let users: Int

    var id: String { "\(countryCode)/\(regionName)" }
}
