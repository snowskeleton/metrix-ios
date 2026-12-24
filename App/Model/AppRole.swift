enum AppRole: String, Codable, CaseIterable, Identifiable, Sendable {
    case viewer, editor, admin

    var id: Self { self }

    var title: String { rawValue.capitalized }
}
