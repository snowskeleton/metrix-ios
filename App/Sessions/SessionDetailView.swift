import SwiftUI

struct SessionDetailView: View {
    @Environment(Workspace.self) private var workspace
    let app: MetrixApp
    let link: SessionLink
    @State private var loader = Loader<SessionDetail>()

    var body: some View {
        LoadedContent(loader: loader, retry: load) { detail in
            let session = detail.session
            List {
                Section {
                    LabeledContent("Started", value: session.startedAt.asDate.formatted(date: .abbreviated, time: .shortened))
                    LabeledContent("Length", value: session.durationSeconds.durationText)
                    LabeledContent("Location", value: Country.place(code: session.countryCode, region: session.regionName))
                    LabeledContent("OS", value: "\(session.osName) \(session.osVersion)")
                    if !session.deviceModel.isEmpty { LabeledContent("Device", value: session.deviceModel) }
                    if !session.appVersion.isEmpty { LabeledContent("Version", value: session.appVersion) }
                }
                Section("Events") {
                    // The list never changes order, so positions are stable identities.
                    ForEach(detail.events.indices, id: \.self) { index in
                        SessionEventRow(event: detail.events[index])
                    }
                }
            }
        }
        .navigationTitle("Session")
        .navigationBarTitleDisplayMode(.inline)
        .task { await load() }
        .refreshable { await load() }
    }

    private func load() async {
        let client = workspace.client
        await loader.load { try await client.session(app: app.id, id: link.id) }
    }
}
