import Foundation

/// The endpoints the screens read from.
extension APIClient {
    func me() async throws -> Me {
        try await get(["me"])
    }

    func apps() async throws -> [MetrixApp] {
        let response: AppsResponse = try await get(["apps"])
        return response.apps
    }

    func metrics(app: String, query: [String: String]) async throws -> KeyMetricsComparison {
        try await get(["apps", app, "stats", "metrics"], query: query)
    }

    func periodic(app: String, query: [String: String]) async throws -> [PeriodStat] {
        try await get(["apps", app, "stats", "periodic"], query: query)
    }

    func top(_ dimension: Dimension, app: String, limit: Int, query: [String: String]) async throws -> [TopValue] {
        var query = query
        query["limit"] = String(limit)
        return try await get(["apps", app, "stats", "top", dimension.rawValue], query: query)
    }

    func properties(app: String, query: [String: String]) async throws -> EventProperties {
        try await get(["apps", app, "stats", "props"], query: query)
    }

    func liveGeo(app: String, query: [String: String]) async throws -> [LiveLocation] {
        try await get(["apps", app, "live", "geo"], query: query)
    }

    func sessions(app: String, offset: Int = 0, query: [String: String]) async throws -> Page<Session> {
        var query = query
        query["offset"] = String(offset)
        let response: SessionsResponse = try await get(["apps", app, "sessions"], query: query)
        return Page(items: response.sessions, total: response.total)
    }

    func session(app: String, id: String) async throws -> SessionDetail {
        try await get(["apps", app, "sessions", id])
    }

    func errors(app: String, offset: Int = 0, query: [String: String]) async throws -> Page<AppError> {
        var query = query
        query["offset"] = String(offset)
        let response: ErrorsResponse = try await get(["apps", app, "errors"], query: query)
        return Page(items: response.errors, total: response.total)
    }

    func errorTypes(app: String, query: [String: String]) async throws -> [ErrorType] {
        try await get(["apps", app, "errors", "types"], query: query)
    }

    func flags(app: String) async throws -> [FeatureFlag] {
        let response: FlagsResponse = try await get(["apps", app, "flags"])
        return response.flags
    }
}
