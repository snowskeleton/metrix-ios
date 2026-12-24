import SwiftUI

struct SessionRow: View {
    let session: Session

    var body: some View {
        VStack(alignment: .leading) {
            HStack(alignment: .firstTextBaseline) {
                Text("\(Country.flag(session.countryCode)) \(Country.place(code: session.countryCode, region: session.regionName))")
                Spacer()
                Text(session.lastAt.asDate, format: .relative(presentation: .numeric, unitsStyle: .narrow))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Text(details)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .combine)
    }

    private var details: String {
        [
            "\(session.osName) \(session.osVersion)".trimmingCharacters(in: .whitespaces),
            session.appVersion.isEmpty ? "" : "v\(session.appVersion)",
            session.eventsCount == 1 ? "1 event" : "\(session.eventsCount.formatted()) events",
            session.durationSeconds.durationText,
        ]
        .filter { !$0.isEmpty }
        .joined(separator: " · ")
    }
}
