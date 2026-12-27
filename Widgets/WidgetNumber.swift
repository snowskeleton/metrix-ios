import SwiftUI

struct WidgetNumber: View {
    let title: String
    let value: String
    let change: Change

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(value)
                    .font(.title2.bold())
                    .minimumScaleFactor(0.6)
                // Without an earlier period there's nothing to compare, and no room to say so.
                if change != .none {
                    ChangeLabel(change: change, font: .caption)
                }
            }
        }
        .lineLimit(1)
        .accessibilityElement(children: .combine)
    }
}
