import SwiftUI

struct FlagEditor: View {
    @Environment(Workspace.self) private var workspace
    @Environment(\.dismiss) private var dismiss
    let app: MetrixApp
    let didSave: () async -> Void
    @State private var draft: FlagDraft
    @State private var edit = Edit()

    init(app: MetrixApp, draft: FlagDraft, didSave: @escaping () async -> Void) {
        self.app = app
        self.didSave = didSave
        _draft = State(initialValue: draft)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Key") {
                    if draft.isNew {
                        TextField("Key", text: $draft.key, prompt: Text("new_checkout"))
                            .accessibilityIdentifier("flagKey")
                    } else {
                        Text(draft.key)
                    }
                }
                Section("Value") {
                    TextField("Value", text: $draft.value, axis: .vertical)
                        .accessibilityIdentifier("flagValue")
                }
            }
            .autocorrectionDisabled()
            .textInputAutocapitalization(.never)
            .navigationTitle(draft.isNew ? "New Flag" : "Edit Flag")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", systemImage: "xmark") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", systemImage: "checkmark", action: save)
                        .disabled(draft.key.isEmpty || edit.isRunning)
                }
            }
            .failureAlert(for: edit)
        }
        .presentationDetents([.medium, .large])
    }

    private func save() {
        let draft = draft
        Task {
            guard await edit.run({ try await workspace.client.setFlag(draft.key, to: draft.value, app: app.id) }) else { return }
            dismiss()
            await didSave()
        }
    }
}
