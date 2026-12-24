import SwiftUI

struct MetricTile: View {
    let title: String
    let value: String
    let current: Double
    let previous: Double

    var body: some View {
        Card {
            Text(title)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.title.bold())
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            ChangeLabel(change: Change(from: previous, to: current))
        }
        .accessibilityElement(children: .combine)
    }
}
