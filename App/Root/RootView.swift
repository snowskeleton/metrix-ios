import SwiftUI
import WidgetKit

struct RootView: View {
    @Environment(AccountStore.self) private var account
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        content
            .onChange(of: scenePhase) { _, phase in
                // So the widgets agree with what was just on screen.
                if phase == .background { WidgetCenter.shared.reloadAllTimelines() }
            }
    }

    @ViewBuilder private var content: some View {
        if let credentials = account.credentials, let client = account.client {
            SignedInView(credentials: credentials, client: client)
                .id(credentials.id)
        } else {
            SignInView(expired: account.expired)
        }
    }
}
