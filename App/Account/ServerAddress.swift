import Foundation

/// Turns what someone types or pastes into a server's base URL.
enum ServerAddress {
    /// Accepts `metrics.example.com`, `https://metrics.example.com/`, or a link copied from the dashboard.
    /// Only the scheme, host and port are kept. Without a scheme, https is assumed.
    static func parse(_ text: String) -> URL? {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        let full = trimmed.contains("://") ? trimmed : "https://\(trimmed)"
        guard let parts = URLComponents(string: full),
              let scheme = parts.scheme?.lowercased(), ["http", "https"].contains(scheme),
              let host = parts.host, !host.isEmpty
        else { return nil }
        var base = URLComponents()
        base.scheme = scheme
        base.host = host.lowercased()
        base.port = parts.port
        return base.url
    }
}
