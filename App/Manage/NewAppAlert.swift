import SwiftUI

/// Asks for a name and creates an app, then switches to it.
struct NewAppAlert: ViewModifier {
    @Environment(Workspace.self) private var workspace: Workspace?
    @Binding var isPresented: Bool
    @State private var name = ""
    @State private var edit = Edit()

    func body(content: Content) -> some View {
        content
            .alert("New App", isPresented: $isPresented) {
                TextField("Name", text: $name)
                Button("Create", action: create)
                Button("Cancel", role: .cancel) { name = "" }
            }
            .failureAlert(for: edit)
    }

    private func create() {
        let entered = name.trimmingCharacters(in: .whitespacesAndNewlines)
        name = ""
        guard let workspace, !entered.isEmpty else { return }
        Task { await edit.run { try await workspace.createApp(named: entered) } }
    }
}

extension View {
    func newAppAlert(isPresented: Binding<Bool>) -> some View {
        modifier(NewAppAlert(isPresented: isPresented))
    }
}
