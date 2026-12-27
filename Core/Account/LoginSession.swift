import Foundation

/// Holds the signed-in session's token and swaps it for a new one about once a day, which keeps the session alive.
///
/// The server retires the old token when the new one is first used. So the order here matters: a new token is saved
/// before any request carries it. If the answer is lost or saving fails, the old token still works.
actor LoginSession {
    static let rotationInterval: TimeInterval = 24 * 3600
    /// How long to wait after a failed attempt, so a flaky connection doesn't slow down every request.
    private static let retryDelay: TimeInterval = 5 * 60

    private var credentials: Credentials
    private let store: CredentialStore
    private let urlSession: URLSession
    private var refreshing: Task<Void, Never>?
    private var notBefore = Date.distantPast
    private var isEnded = false

    init(credentials: Credentials, store: CredentialStore, urlSession: URLSession = APIClient.defaultSession) {
        self.credentials = credentials
        self.store = store
        self.urlSession = urlSession
    }

    /// The token to send with a request, renewed first if it's due. Requests made meanwhile wait for the same renewal.
    func token() async -> String {
        if let refreshing {
            await refreshing.value
        } else if !isEnded, Date.now.timeIntervalSince(credentials.rotatedAt) > Self.rotationInterval, Date.now >= notBefore {
            // Its own task, so that leaving a screen can't cancel a renewal half way.
            let task = Task { await refresh() }
            refreshing = task
            await task.value
            refreshing = nil
        }
        return credentials.token
    }

    func isCurrent(_ token: String) -> Bool {
        token == credentials.token
    }

    /// Stops renewals, so that none can store a token after signing out.
    func end() {
        isEnded = true
    }

    private func refresh() async {
        let client = APIClient(server: credentials.server, session: urlSession, fixedToken: credentials.token)
        do {
            let response: TokenResponse = try await client.post(["auth", "refresh"], body: [String: String]())
            guard !isEnded else { return }
            var renewed = credentials
            renewed.token = response.token
            renewed.rotatedAt = .now
            try store.save(renewed)
            credentials = renewed
        } catch {
            // Carry on with the old token. If the server refuses that too, the request itself will say so.
            // Servers from before rotating sessions answer 404 here; there the session just ends after its 30 days.
            notBefore = .now.addingTimeInterval(Self.retryDelay)
        }
    }
}
