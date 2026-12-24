import SwiftUI

/// A label and a number over a bar that shows the value's size next to the largest one.
struct BreakdownBar: View {
    let label: String
    let value: Int
    let share: Double

    var body: some View {
        HStack {
            Text(label)
                .lineLimit(2)
            Spacer()
            Text(value.metricText)
                .monospacedDigit()
        }
        .padding(.horizontal, 10)
        .frame(minHeight: 44)
        .background {
            Rectangle()
                .fill(Color.accentColor.quaternary)
                .scaleEffect(x: share, anchor: .leading)
        }
        .clipShape(.rect(cornerRadius: 8))
        .contentShape(.rect)
    }
}
