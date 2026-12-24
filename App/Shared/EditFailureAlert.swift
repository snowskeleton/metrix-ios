import SwiftUI

struct EditFailureAlert: ViewModifier {
    @Bindable var edit: Edit

    func body(content: Content) -> some View {
        content.alert("Couldn't Save", item: $edit.errorMessage) { _ in
            Button("OK") {}
        } message: { message in
            Text(message)
        }
    }
}

extension View {
    func failureAlert(for edit: Edit) -> some View {
        modifier(EditFailureAlert(edit: edit))
    }
}
