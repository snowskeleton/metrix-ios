/// The answer to both logging in and refreshing: a session token.
struct TokenResponse: Decodable {
    let token: String
}
