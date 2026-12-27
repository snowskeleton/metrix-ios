/// An error or crash an app reported.
struct AppError: Decodable, Identifiable, Hashable, Sendable {
    let id: String
    let ts: Double
    let message: String
    let type: String
    let stackTrace: String
    let platform: String
    let osName: String
    let osVersion: String
    let appVersion: String
    let sdkVersion: String
    let sessionId: String
    let severity: String
    let kind: String

    var isFatal: Bool { severity == "fatal" }
}
