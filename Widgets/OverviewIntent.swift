import AppIntents

struct OverviewIntent: WidgetConfigurationIntent, StatsConfiguration {
    static let title: LocalizedStringResource = "Overview"

    @Parameter(title: "App") var app: AppChoice?
    @Parameter(title: "Period", default: .week) var period: Period
}
