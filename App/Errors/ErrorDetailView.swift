import SwiftUI

struct ErrorDetailView: View {
    let error: AppError

    var body: some View {
        List {
            Section {
                Text(error.message)
                    .textSelection(.enabled)
                LabeledContent("When", value: error.ts.asDate.formatted(date: .abbreviated, time: .standard))
                LabeledContent("OS", value: "\(error.osName) \(error.osVersion)")
                if !error.appVersion.isEmpty { LabeledContent("Version", value: error.appVersion) }
                if !error.severity.isEmpty { LabeledContent("Severity", value: error.severity.capitalized) }
                if !error.kind.isEmpty { LabeledContent("Kind", value: error.kind) }
                if !error.sessionId.isEmpty {
                    NavigationLink("Session", value: SessionLink(id: error.sessionId))
                }
            }
            Section("Stack Trace") {
                if error.stackTrace.isEmpty {
                    Text("None was reported.")
                        .foregroundStyle(.secondary)
                } else {
                    // Scrolls sideways so each frame stays on one line.
                    ScrollView(.horizontal) {
                        Text(error.stackTrace)
                            .font(.footnote.monospaced())
                            .textSelection(.enabled)
                    }
                }
            }
        }
        .navigationTitle(error.type)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                ShareLink(item: "\(error.type): \(error.message)\n\n\(error.stackTrace)")
            }
        }
    }
}
