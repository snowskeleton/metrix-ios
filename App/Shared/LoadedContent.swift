import SwiftUI

/// Shows a loader's value, or a spinner or an error in its place.
struct LoadedContent<Value: Sendable, Content: View>: View {
    let loader: Loader<Value>
    let retry: () async -> Void
    @ViewBuilder let content: (Value) -> Content

    var body: some View {
        if let value = loader.value {
            content(value)
        } else if let message = loader.errorMessage {
            FailureView(message: message, retry: retry)
        } else {
            ProgressView()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}
