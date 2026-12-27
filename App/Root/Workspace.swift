import Foundation
import Observation

/// What the signed-in screens share: the server connection, the apps, the chosen app and the filters.
@Observable @MainActor
final class Workspace {
    private static let selectionKey = "selectedAppID"

    let client: APIClient
    private(set) var apps: [MetrixApp]?
    private(set) var me: Me?
    private(set) var errorMessage: String?
    var filters = Filters()
    var tab = MainTab.dashboard
    var selectedAppID: String? {
        didSet { defaults.set(selectedAppID, forKey: Self.selectionKey) }
    }
    @ObservationIgnored private let defaults: UserDefaults

    init(client: APIClient, defaults: UserDefaults = .standard) {
        self.client = client
        self.defaults = defaults
        selectedAppID = defaults.string(forKey: Self.selectionKey)
    }

    var selectedApp: MetrixApp? {
        apps?.first { $0.id == selectedAppID }
    }

    /// Whether the user may do something, so screens only offer what the server would allow.
    func can(_ permission: AppPermission, in app: MetrixApp) -> Bool {
        me?.apps.first { $0.id == app.id }?.permissions.contains(permission.rawValue) ?? false
    }

    var canCreateApps: Bool {
        me?.globalPermissions.contains("apps:create") ?? false
    }

    /// Shows the numbers a tapped widget showed.
    func open(_ link: StatsLink) {
        // Before the apps have loaded any id will do: loading them replaces one that isn't there.
        guard apps?.contains(where: { $0.id == link.appID }) ?? true else { return }
        selectedAppID = link.appID
        filters = Filters(period: link.period)
        tab = .dashboard
    }

    func createApp(named name: String) async throws {
        let app = try await client.createApp(name: name)
        await loadApps()
        selectedAppID = app.id
    }

    func loadApps() async {
        do {
            async let apps = client.apps()
            async let me = client.me()
            let loaded = try await apps
            self.me = try await me
            self.apps = loaded
            errorMessage = nil
            if !loaded.contains(where: { $0.id == selectedAppID }) {
                // Start on an app that has something to show.
                selectedAppID = (loaded.first(where: \.hasEvents) ?? loaded.first)?.id
            }
        } catch {
            guard !Task.isCancelled else { return }
            errorMessage = error.localizedDescription
        }
    }
}
