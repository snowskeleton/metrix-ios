import SwiftUI

/// The app's name, key and members, and deleting it.
struct ManageAppView: View {
    @Environment(Workspace.self) private var workspace
    let app: MetrixApp
    @State private var edit = Edit()
    @State private var name = ""
    @State private var isRenaming = false
    @State private var isRotating = false
    @State private var isDeleting = false
    @State private var confirmation = ""

    var body: some View {
        Form {
            Section {
                LabeledContent("Name", value: app.name)
                if workspace.can(.rename, in: app) {
                    Button("Rename", action: askForName)
                        .alert("Rename App", isPresented: $isRenaming) {
                            TextField("Name", text: $name)
                            Button("Rename", action: rename)
                            Button("Cancel", role: .cancel) {}
                        }
                }
            }
            Section {
                LabeledContent("App Key") {
                    Text(app.appKey)
                        .monospaced()
                        .textSelection(.enabled)
                }
                ShareLink("Share Key", item: app.appKey)
                if workspace.can(.delete, in: app) {
                    Button("Replace Key", role: .destructive) { isRotating = true }
                        .confirmationDialog("Replace the app key?", isPresented: $isRotating, titleVisibility: .visible) {
                            Button("Replace Key", role: .destructive, action: rotateKey)
                        } message: {
                            Text("Copies of your app that use the old key stop sending events within a minute, until they're updated.")
                        }
                }
            } footer: {
                Text("Your app's SDK uses this key to send events.")
            }
            if workspace.can(.readMembers, in: app) {
                Section {
                    NavigationLink("Members", value: DashboardPage.members)
                }
            }
            if workspace.can(.delete, in: app) {
                Section {
                    Button("Delete App", role: .destructive, action: askToDelete)
                        .alert("Delete \(app.name)?", isPresented: $isDeleting) {
                            TextField("App name", text: $confirmation)
                            Button("Delete", role: .destructive, action: delete)
                                .disabled(confirmation != app.name)
                            Button("Cancel", role: .cancel) {}
                        } message: {
                            Text("This erases all its events, sessions, errors and flags, and can't be undone. Type the app's name to confirm.")
                        }
                }
            }
        }
        .disabled(edit.isRunning)
        .failureAlert(for: edit)
        .navigationTitle("Manage App")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func askForName() {
        name = app.name
        isRenaming = true
    }

    private func askToDelete() {
        confirmation = ""
        isDeleting = true
    }

    private func rename() {
        let entered = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !entered.isEmpty, entered != app.name else { return }
        change { try await workspace.client.renameApp(app.id, to: entered) }
    }

    private func rotateKey() {
        change { try await workspace.client.rotateKey(app: app.id) }
    }

    private func delete() {
        change { try await workspace.client.deleteApp(app.id) }
    }

    /// Changes the app, then reloads the list of apps that every screen takes it from.
    private func change(_ request: @escaping @MainActor () async throws -> Void) {
        Task {
            await edit.run {
                try await request()
                await workspace.loadApps()
            }
        }
    }
}
