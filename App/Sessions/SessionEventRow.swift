import SwiftUI

struct SessionEventRow: View {
    let event: SessionEvent

    var body: some View {
        VStack(alignment: .leading) {
            HStack(alignment: .firstTextBaseline) {
                Text(event.name)
                Spacer()
                Text(event.ts.asDate, format: .dateTime.hour().minute().second())
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
            }
            ForEach(event.properties, id: \.key) { property in
                Text("\(property.key): \(property.value)")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .accessibilityElement(children: .combine)
    }
}
