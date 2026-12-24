import Foundation

extension Double {
    /// `1,234`, `56.7`, or `12.3K` from ten thousand up.
    var metricText: String {
        if abs(self) >= 10_000 {
            formatted(.number.notation(.compactName).precision(.fractionLength(0...1)))
        } else {
            formatted(.number.precision(.fractionLength(0...1)))
        }
    }

    /// Seconds as `1m 20s`.
    var durationText: String {
        Duration.seconds(rounded()).formatted(.units(allowed: [.hours, .minutes, .seconds], width: .narrow, maximumUnitCount: 2))
    }

    /// The moment this many epoch milliseconds stand for.
    var asDate: Date {
        Date(timeIntervalSince1970: self / 1000)
    }
}

extension Int {
    var metricText: String { Double(self).metricText }
}
