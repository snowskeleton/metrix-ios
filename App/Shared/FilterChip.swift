import SwiftUI

struct FilterChip: View {
    let key: FilterKey
    let value: String
    let remove: () -> Void

    var body: some View {
        Button(action: remove) {
            HStack {
                Text("\(key.title): \(key == .country ? Country.name(value) : value)")
                Image(systemName: "xmark")
                    .imageScale(.small)
                    .accessibilityHidden(true)
            }
            .font(.subheadline)
            .frame(minHeight: 28)
        }
        .buttonStyle(.bordered)
        .buttonBorderShape(.capsule)
        .accessibilityHint("Removes this filter")
    }
}
