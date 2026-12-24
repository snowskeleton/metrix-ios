struct SessionsResponse: Decodable {
    let sessions: [Session]
    let total: Int
}
