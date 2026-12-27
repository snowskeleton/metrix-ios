import AppIntents

extension ChartMetric: AppEnum {
    static let typeDisplayRepresentation: TypeDisplayRepresentation = "Metric"
    static let caseDisplayRepresentations: [ChartMetric: DisplayRepresentation] = [
        .users: "Daily Users",
        .sessions: "Sessions",
        .events: "Events",
    ]
}
