import SwiftUI

struct BreakdownRow: View {
    let label: String
    let value: Int
    let share: Double
    /// Nil when the row can't be used as a filter.
    let action: (() -> Void)?

    var body: some View {
        if let action {
            Button(action: action) {
                BreakdownBar(label: label, value: value, share: share)
            }
            .buttonStyle(.plain)
            .accessibilityHint("Filters the dashboard by this")
        } else {
            BreakdownBar(label: label, value: value, share: share)
                .accessibilityElement(children: .combine)
        }
    }
}
