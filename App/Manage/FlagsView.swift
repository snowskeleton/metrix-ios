import SwiftUI

struct FlagsView: View {
    @Environment(Workspace.self) private var workspace
    let app: MetrixApp
    @State private var loader = Loader<[FeatureFlag]>()
    @State private var edit = Edit()
    @State private var draft: FlagDraft?

    var body: some View {
        let canEdit = workspace.can(.editFlags, in: app)
        LoadedContent(loader: loader, retry: load) { flags in
            List {
                if let message = loader.errorMessage {
                    ErrorBanner(message: message)
                }
                ForEach(flags) { flag in
                    Button { draft = FlagDraft(flag: flag) } label: {
                        FlagRow(flag: flag)
                    }
                    .buttonStyle(.plain)
                    .disabled(!canEdit)
                    .swipeActions {
                        if canEdit {
                            Button("Delete", systemImage: "trash", role: .destructive) { delete(flag) }
                        }
                    }
                }
            }
            .overlay {
                if flags.isEmpty {
                    ContentUnavailableView("No Feature Flags", systemImage: "flag", description: Text("Your app can read flags to turn features on or off."))
                }
            }
        }
        .navigationTitle("Feature Flags")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if canEdit {
                ToolbarItem(placement: .primaryAction) {
                    Button("New Flag", systemImage: "plus") { draft = FlagDraft() }
                }
            }
        }
        .sheet(item: $draft) { draft in
            FlagEditor(app: app, draft: draft, didSave: load)
        }
        .failureAlert(for: edit)
        .task { await load() }
        .refreshable { await load() }
    }

    private func delete(_ flag: FeatureFlag) {
        Task {
            await edit.run { try await workspace.client.deleteFlag(flag.key, app: app.id) }
            await load()
        }
    }

    private func load() async {
        let client = workspace.client
        await loader.load { try await client.flags(app: app.id) }
    }
}
