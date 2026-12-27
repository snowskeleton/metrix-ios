import SwiftUI

/// The app's name, the period, and a mark when the numbers are old.
struct WidgetHeader: View {
    let appName: String
    let period: Period
    let isOutdated: Bool

    var body: some View {
        HStack(spacing: 4) {
            Text(appName)
                .fontWeight(.semibold)
            Spacer(minLength: 4)
            if isOutdated {
                Image(systemName: "wifi.slash")
                    .accessibilityLabel("Offline")
            }
            Text(period.shortTitle)
                .foregroundStyle(.secondary)
                .accessibilityLabel(period.rawValue)
                .layoutPriority(1)
        }
        .font(.caption)
        .lineLimit(1)
    }
}
