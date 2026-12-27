import Foundation

/// What the app keeps after signing in: a login session's token, never the password.
struct Credentials: Codable, Equatable, Sendable {
    /// Names this sign-in. Stays the same when the token is replaced.
    let id: UUID
    let server: URL
    let email: String
    var token: String
    /// When the server issued the token.
    var rotatedAt: Date
}
