/// What a widget has to show.
enum StatsResult: Equatable, Sendable {
    /// Outdated when the server couldn't be reached and these are the last numbers it gave.
    case stats(AppStats, isOutdated: Bool)
    case signedOut
    case noApps
    /// The chosen app was deleted, or the user lost access to it.
    case appNotFound
    case unavailable
}
