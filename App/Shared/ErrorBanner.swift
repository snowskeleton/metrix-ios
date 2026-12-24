import SwiftUI

/// Says that what's on screen is out of date because refreshing it failed.
struct ErrorBanner: View {
    let message: String

    var body: some View {
        Label("Couldn't refresh. \(message)", systemImage: "exclamationmark.triangle.fill")
            .font(.subheadline)
            .foregroundStyle(.orange)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}
