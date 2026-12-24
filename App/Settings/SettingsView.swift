import SwiftUI

struct SettingsView: View {
    @Environment(AccountStore.self) private var account
    @Environment(\.dismiss) private var dismiss
    @State private var isConfirming = false
    @State private var isSigningOut = false
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            Form {
                if let credentials = account.credentials {
                    Section("Account") {
                        LabeledContent("Server", value: credentials.server.host() ?? "")
                        LabeledContent("Email", value: credentials.email)
                        Link("Open Dashboard in Browser", destination: credentials.server)
                    }
                }
                Section {
                    Button("Sign Out", role: .destructive) { isConfirming = true }
                        .disabled(isSigningOut)
                        .confirmationDialog("Sign out of this server?", isPresented: $isConfirming, titleVisibility: .visible) {
                            Button("Sign Out", role: .destructive, action: signOut)
                        }
                } footer: {
                    Text("You stay signed in as long as you open the app at least every 90 days. If you lose this device, change your password on the server's website to sign it out.")
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done", systemImage: "checkmark") { dismiss() }
                }
            }
            .alert("Couldn't Reach the Server", item: $errorMessage) { _ in
                Button("Sign Out Anyway", role: .destructive) { Task { await account.forget() } }
                Button("Cancel", role: .cancel) {}
            } message: { message in
                Text("\(message) Signing out anyway removes the session from this device, but it stays valid on the server until it expires.")
            }
        }
    }

    private func signOut() {
        isSigningOut = true
        Task {
            do {
                try await account.signOut()
            } catch {
                errorMessage = error.localizedDescription
            }
            isSigningOut = false
        }
    }
}
