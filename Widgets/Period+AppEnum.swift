import AppIntents

extension Period: AppEnum {
    static let typeDisplayRepresentation: TypeDisplayRepresentation = "Period"
    static let caseDisplayRepresentations: [Period: DisplayRepresentation] = [
        .day: "Last 24 Hours",
        .week: "Last 7 Days",
        .month: "Last 30 Days",
        .quarter: "Last 90 Days",
        .year: "Last 12 Months",
    ]
}
