import SwiftUI

struct NewMemberView: View {
    @Environment(Workspace.self) private var workspace
    @Environment(\.dismiss) private var dismiss
    let app: MetrixApp
    let didSave: () async -> Void
    @State private var email = ""
    @State private var role = AppRole.viewer
    @State private var edit = Edit()

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Email", text: $email)
                        .keyboardType(.emailAddress)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                    Picker("Role", selection: $role) {
                        ForEach(AppRole.allCases) { Text($0.title).tag($0) }
                    }
                } footer: {
                    Text("Viewers read the data. Editors can also change flags and rename the app. Admins can do everything, including deleting it. The person needs an account on the server first.")
                }
            }
            .navigationTitle("Add Member")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", systemImage: "xmark") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add", systemImage: "checkmark", action: save)
                        .disabled(email.isEmpty || edit.isRunning)
                }
            }
            .failureAlert(for: edit)
        }
        .presentationDetents([.medium, .large])
    }

    private func save() {
        let entered = email.trimmingCharacters(in: .whitespacesAndNewlines)
        let role = role
        Task {
            guard await edit.run({ try await workspace.client.setMember(email: entered, role: role, app: app.id) }) else { return }
            dismiss()
            await didSave()
        }
    }
}
