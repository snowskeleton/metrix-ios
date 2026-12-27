import WidgetKit

struct StatsEntry<Configuration: StatsConfiguration & Sendable>: TimelineEntry {
    let date: Date
    let configuration: Configuration
    let result: StatsResult
}
