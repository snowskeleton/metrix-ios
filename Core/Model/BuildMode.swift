enum BuildMode: String, CaseIterable, Identifiable, Sendable {
    case release, debug

    var id: Self { self }

    var title: String {
        switch self {
        case .release: "Release Builds"
        case .debug: "Debug Builds"
        }
    }
}
