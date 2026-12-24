import SwiftUI

struct RootView: View {
    @Environment(AccountStore.self) private var account

    var body: some View {
        if let credentials = account.credentials, let client = account.client {
            SignedInView(credentials: credentials, client: client)
                .id(credentials.id)
        } else {
            SignInView(expired: account.expired)
        }
    }
}
