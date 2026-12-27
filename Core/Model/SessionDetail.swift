/// A session with its events, oldest first.
struct SessionDetail: Decodable, Equatable, Sendable {
    let session: Session
    let events: [SessionEvent]

    private enum CodingKeys: CodingKey {
        case events
    }

    /// The API returns the session's own fields and `events` side by side.
    init(from decoder: Decoder) throws {
        session = try Session(from: decoder)
        events = try decoder.container(keyedBy: CodingKeys.self).decode([SessionEvent].self, forKey: .events)
    }
}
