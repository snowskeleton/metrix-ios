import AppIntents

struct ActivityIntent: WidgetConfigurationIntent, StatsConfiguration {
    static let title: LocalizedStringResource = "Activity"

    @Parameter(title: "App") var app: AppChoice?
    @Parameter(title: "Metric", default: .sessions) var metric: ChartMetric
    @Parameter(title: "Period", default: .week) var period: Period
}
