import SwiftUI

/// Who has access to an app, and with which role.
struct MembersView: View {
    @Environment(Workspace.self) private var workspace
    let app: MetrixApp
    @State private var loader = Loader<[AppMember]>()
    @State private var edit = Edit()
    @State private var isAdding = false

    var body: some View {
        let canEdit = workspace.can(.editMembers, in: app)
        LoadedContent(loader: loader, retry: load) { members in
            List {
                if let message = loader.errorMessage {
                    ErrorBanner(message: message)
                }
                Section {
                    ForEach(members) { member in
                        MemberRow(member: member, canEdit: canEdit) { set($0, for: member) }
                            .swipeActions {
                                if canEdit {
                                    Button("Remove", systemImage: "person.badge.minus", role: .destructive) { remove(member) }
                                }
                            }
                    }
                } footer: {
                    Text("The server's owners and admins can open every app and aren't listed here.")
                }
            }
        }
        .disabled(edit.isRunning)
        .navigationTitle("Members")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if canEdit {
                ToolbarItem(placement: .primaryAction) {
                    Button("Add Member", systemImage: "person.badge.plus") { isAdding = true }
                }
            }
        }
        .sheet(isPresented: $isAdding) {
            NewMemberView(app: app, didSave: load)
        }
        .failureAlert(for: edit)
        .task { await load() }
        .refreshable { await load() }
    }

    private func set(_ role: AppRole, for member: AppMember) {
        change { try await workspace.client.setMember(email: member.email, role: role, app: app.id) }
    }

    private func remove(_ member: AppMember) {
        change { try await workspace.client.removeMember(member.userId, app: app.id) }
    }

    private func change(_ request: @escaping @MainActor () async throws -> Void) {
        Task {
            await edit.run(request)
            await load()
            // The change may have been to the user's own access.
            await workspace.loadApps()
        }
    }

    private func load() async {
        let client = workspace.client
        await loader.load { try await client.members(app: app.id) }
    }
}
