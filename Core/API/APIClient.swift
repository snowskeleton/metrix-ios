import Foundation

/// Sends requests to one Metrix server's public REST API (`/api/v1`).
struct APIClient: Sendable {
    let server: URL
    var session: URLSession = Self.defaultSession
    /// Supplies the token for each request, and keeps it fresh.
    var login: LoginSession?
    /// A token to send as it is, for renewing it.
    var fixedToken: String?
    /// Called when the server refuses the current token, so the app can ask the user to sign in again.
    var onUnauthorized: (@Sendable () async -> Void)?

    /// Nothing is cached on disk, and the login cookie is ignored: only the bearer token identifies us.
    static let defaultSession: URLSession = {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.httpCookieStorage = nil
        configuration.httpShouldSetCookies = false
        configuration.timeoutIntervalForRequest = 30
        return URLSession(configuration: configuration)
    }()

    func get<Response: Decodable>(_ path: [String], query: [String: String] = [:]) async throws -> Response {
        try await send("GET", path, query: query, body: nil)
    }

    func post<Response: Decodable>(_ path: [String], body: some Encodable) async throws -> Response {
        try await send("POST", path, query: [:], body: JSONEncoder().encode(body))
    }

    func put<Response: Decodable>(_ path: [String], body: some Encodable) async throws -> Response {
        try await send("PUT", path, query: [:], body: JSONEncoder().encode(body))
    }

    func patch<Response: Decodable>(_ path: [String], body: some Encodable) async throws -> Response {
        try await send("PATCH", path, query: [:], body: JSONEncoder().encode(body))
    }

    func delete<Response: Decodable>(_ path: [String], query: [String: String] = [:]) async throws -> Response {
        try await send("DELETE", path, query: query, body: nil)
    }

    /// Percent-encodes each path component and query value on its own. Session ids and event names come from
    /// whatever an app sent, so they may hold `/`, `&` or `+` (which the server would read as a space).
    func url(_ path: [String], query: [String: String]) throws -> URL {
        let allowed = CharacterSet(charactersIn: "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789-._~")
        func encode(_ text: String) -> String {
            text.addingPercentEncoding(withAllowedCharacters: allowed) ?? ""
        }
        var components = URLComponents(url: server, resolvingAgainstBaseURL: false)
        components?.percentEncodedPath = "/api/v1/" + path.map(encode).joined(separator: "/")
        if !query.isEmpty {
            components?.percentEncodedQuery = query.sorted { $0.key < $1.key }
                .map { "\(encode($0.key))=\(encode($0.value))" }
                .joined(separator: "&")
        }
        guard let url = components?.url else { throw URLError(.badURL) }
        return url
    }

    private func send<Response: Decodable>(_ method: String, _ path: [String], query: [String: String], body: Data?) async throws -> Response {
        var request = URLRequest(url: try url(path, query: query))
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        let token = if let login { await login.token() } else { fixedToken }
        if let token {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        if let body {
            request.httpBody = body
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        }

        let (data, response) = try await session.data(for: request)
        let status = (response as? HTTPURLResponse)?.statusCode ?? 0
        guard (200..<300).contains(status) else {
            // Only Metrix's own envelope counts as its answer. A proxy's 401 page must not sign the user out.
            guard let detail = try? JSONDecoder().decode(APIErrorBody.self, from: data).error else {
                if status >= 500 {
                    throw APIError.server(status: status, message: "The server had a problem (\(status)). Try again in a moment.")
                }
                throw APIError.notMetrix
            }
            if status == 401 {
                // A slow request may still carry a token that has been replaced since. That says nothing about the new one.
                if let login, let token, await login.isCurrent(token) { await onUnauthorized?() }
                throw APIError.unauthorized(detail.message)
            }
            throw APIError.server(status: status, message: detail.message)
        }
        do {
            return try JSONDecoder().decode(Response.self, from: data)
        } catch {
            throw APIError.notMetrix
        }
    }
}
