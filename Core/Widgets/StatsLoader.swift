import Foundation

/// Gets a widget's numbers from the server, using the app's sign-in.
///
/// It never renews the token. Only the app does: it keeps the token in memory, and a renewal here would end that one
/// and sign the user out.
struct StatsLoader {
    var store = CredentialStore()
    var urlSession = Self.defaultSession
    var defaults = UserDefaults.standard

    /// The system gives a widget about half a minute for everything.
    private static let defaultSession: URLSession = {
        let configuration = APIClient.defaultSession.configuration
        configuration.timeoutIntervalForRequest = 10
        return URLSession(configuration: configuration)
    }()

    /// Without an app id, the first app that has events.
    func load(appID: String?, period: Period, now: Date = .now) async -> StatsResult {
        let credentials: Credentials
        do {
            guard let saved = try store.read() else {
                forgetStats(except: nil)
                return .signedOut
            }
            credentials = saved
        } catch {
            return .unavailable
        }

        let key = "\(Self.prefix)\(credentials.id).\(period.rawValue).\(appID ?? "")"
        do {
            let result = try await request { try await fetch(appID: appID, period: period, now: now, client: $0) }
            if case .stats(let stats, _) = result {
                forgetStats(except: credentials.id)
                defaults.set(try? JSONEncoder().encode(stats), forKey: key)
            }
            return result
        } catch APIError.unauthorized {
            return .signedOut
        } catch {
            guard let data = defaults.data(forKey: key), let stats = try? JSONDecoder().decode(AppStats.self, from: data) else {
                return .unavailable
            }
            return .stats(stats, isOutdated: true)
        }
    }

    func apps() async throws -> [MetrixApp] {
        try await request { try await $0.apps() }
    }

    /// Tries again when the app replaced the token in the meantime.
    private func request<Value>(_ operation: (APIClient) async throws -> Value) async throws -> Value {
        guard let first = try store.read() else { throw APIError.unauthorized("Not signed in") }
        do {
            return try await operation(client(first))
        } catch let error as APIError {
            guard case .unauthorized = error, let second = try store.read(), second.token != first.token else { throw error }
            return try await operation(client(second))
        }
    }

    private func client(_ credentials: Credentials) -> APIClient {
        APIClient(server: credentials.server, session: urlSession, fixedToken: credentials.token)
    }

    private func fetch(appID: String?, period: Period, now: Date, client: APIClient) async throws -> StatsResult {
        let apps = try await client.apps()
        let chosen = if let appID { apps.first { $0.id == appID } } else { apps.first(where: \.hasEvents) ?? apps.first }
        guard let app = chosen else { return appID == nil ? .noApps : .appNotFound }
        let query = Filters(period: period).query(endingAt: now)
        async let metrics = client.metrics(app: app.id, query: query)
        async let stats = client.periodic(app: app.id, query: query)
        let data = try await DashboardData(
            metrics: metrics,
            stats: stats,
            range: period.range(endingAt: now),
            granularity: period.granularity
        )
        return .stats(AppStats(appID: app.id, appName: app.name, data: data), isOutdated: false)
    }

    private static let prefix = "stats."

    /// Drops the numbers remembered for earlier sign-ins.
    private func forgetStats(except id: UUID?) {
        for key in defaults.dictionaryRepresentation().keys where key.hasPrefix(Self.prefix) {
            if let id, key.hasPrefix("\(Self.prefix)\(id).") { continue }
            defaults.removeObject(forKey: key)
        }
    }
}
