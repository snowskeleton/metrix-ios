import Foundation
import Observation
import WidgetKit

/// Whether someone is signed in, and as whom.
@Observable @MainActor
final class AccountStore {
    /// Tells who is signed in. Its token may be out of date; `LoginSession` has the current one.
    private(set) var credentials: Credentials?
    /// The account whose session ended, to prefill the sign-in form.
    private(set) var expired: Credentials?

    @ObservationIgnored private let store: CredentialStore
    @ObservationIgnored private let urlSession: URLSession
    @ObservationIgnored private var session: LoginSession?

    init(store: CredentialStore = CredentialStore(), urlSession: URLSession = APIClient.defaultSession) {
        self.store = store
        self.urlSession = urlSession
        if let saved = store.load() { begin(saved) }
    }

    /// The signed-in connection to the server.
    var client: APIClient? {
        guard let credentials, let session else { return nil }
        return APIClient(server: credentials.server, session: urlSession, login: session) { [weak self] in
            await self?.sessionEnded(credentials)
        }
    }

    func signIn(server: URL, email: String, password: String) async throws {
        let anonymous = APIClient(server: server, session: urlSession)
        let login: TokenResponse = try await anonymous.post(["auth", "login"], body: LoginRequest(email: email, password: password))
        let new = Credentials(id: UUID(), server: server, email: email, token: login.token, rotatedAt: .now)
        try store.save(new)
        expired = nil
        begin(new)
        WidgetCenter.shared.reloadAllTimelines()
    }

    /// Ends the session on the server, then forgets it here. Throws, still signed in, when the server can't be reached.
    func signOut() async throws {
        guard let client else { return }
        do {
            let _: Acknowledgement = try await client.post(["auth", "logout"], body: [String: String]())
        } catch APIError.unauthorized {
            // It had already ended.
        }
        await forget()
    }

    /// Forgets the session on this device only. On the server it ends when it goes unused for 90 days.
    func forget() async {
        let ending = session
        credentials = nil
        session = nil
        await ending?.end()
        // A sign-in may have happened while waiting.
        if credentials == nil {
            store.clear()
            WidgetCenter.shared.reloadAllTimelines()
        }
    }

    /// Ignores a late answer about a sign-in that has already been replaced.
    private func sessionEnded(_ ended: Credentials) async {
        guard ended.id == credentials?.id else { return }
        expired = ended
        await forget()
    }

    private func begin(_ new: Credentials) {
        session = LoginSession(credentials: new, store: store, urlSession: urlSession)
        credentials = new
    }
}
