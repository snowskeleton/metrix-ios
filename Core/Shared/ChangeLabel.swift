import SwiftUI

struct ChangeLabel: View {
    let change: Change
    var font = Font.subheadline

    var body: some View {
        HStack(spacing: 4) {
            switch change {
            case .none:
                Text("No earlier data").foregroundStyle(.secondary)
            case .same:
                Text("No change").foregroundStyle(.secondary)
            case .up(let amount):
                Image(systemName: "arrow.up").accessibilityLabel("Up")
                Text(amount, format: .percent.precision(.fractionLength(0)))
            case .down(let amount):
                Image(systemName: "arrow.down").accessibilityLabel("Down")
                Text(amount, format: .percent.precision(.fractionLength(0)))
            }
        }
        .font(font)
        .foregroundStyle(color)
    }

    private var color: Color {
        switch change {
        case .up: .green
        case .down: .red
        case .none, .same: .secondary
        }
    }
}
