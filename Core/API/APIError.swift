import Foundation

/// Why a request failed, in words that can go on screen.
enum APIError: LocalizedError, Equatable {
    /// The token or session was refused (revoked, expired, or the user was disabled).
    case unauthorized(String)
    /// The server answered with its own error message.
    case server(status: Int, message: String)
    /// Something answered, but not in Metrix's format.
    case notMetrix

    var errorDescription: String? {
        switch self {
        case .unauthorized(let message): message
        case .server(_, let message): message
        case .notMetrix: "That address didn't answer like a Metrix server. Check the URL."
        }
    }
}
