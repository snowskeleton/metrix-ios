import AppIntents

struct AppChoiceQuery: EntityQuery {
    /// Always answers with every id. One left out would make the widget fall back to another app without saying so.
    func entities(for identifiers: [String]) async -> [AppChoice] {
        let apps = (try? await StatsLoader().apps()) ?? []
        return identifiers.map { id in
            AppChoice(id: id, name: apps.first { $0.id == id }?.name ?? "Unknown")
        }
    }

    func suggestedEntities() async throws -> [AppChoice] {
        try await StatsLoader().apps().map { AppChoice(id: $0.id, name: $0.name) }
    }
}
