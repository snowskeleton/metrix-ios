import Foundation

/// The link behind a widget: `metrix://stats?app=<id>&period=<period>`.
struct StatsLink: Equatable {
    let appID: String
    let period: Period

    init(appID: String, period: Period) {
        self.appID = appID
        self.period = period
    }

    init?(_ url: URL) {
        guard url.scheme == "metrix", url.host() == "stats",
              let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems,
              let app = items.first(where: { $0.name == "app" })?.value,
              let period = items.first(where: { $0.name == "period" })?.value.flatMap(Period.init)
        else { return nil }
        self.init(appID: app, period: period)
    }

    var url: URL? {
        var components = URLComponents()
        components.scheme = "metrix"
        components.host = "stats"
        components.queryItems = [URLQueryItem(name: "app", value: appID), URLQueryItem(name: "period", value: period.rawValue)]
        return components.url
    }
}
