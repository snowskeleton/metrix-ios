import AppIntents
import WidgetKit

struct StatsProvider<Configuration: WidgetConfigurationIntent & StatsConfiguration>: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> StatsEntry<Configuration> {
        sample(Configuration())
    }

    func snapshot(for configuration: Configuration, in context: Context) async -> StatsEntry<Configuration> {
        context.isPreview ? sample(configuration) : await entry(configuration)
    }

    func timeline(for configuration: Configuration, in context: Context) async -> Timeline<StatsEntry<Configuration>> {
        let entry = await entry(configuration)
        // The system allows a widget some 40 to 70 updates a day.
        let isCurrent = if case .stats(_, isOutdated: false) = entry.result { true } else { false }
        return Timeline(entries: [entry], policy: .after(.now.addingTimeInterval(isCurrent ? 30 * 60 : 15 * 60)))
    }

    private func entry(_ configuration: Configuration) async -> StatsEntry<Configuration> {
        let result = await StatsLoader().load(appID: configuration.app?.id, period: configuration.period)
        return StatsEntry(date: .now, configuration: configuration, result: result)
    }

    private func sample(_ configuration: Configuration) -> StatsEntry<Configuration> {
        StatsEntry(date: .now, configuration: configuration, result: .stats(.sample(for: configuration.period), isOutdated: false))
    }
}
