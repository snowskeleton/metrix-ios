import SwiftUI

@main
struct MetrixApplication: App {
    @State private var account = AccountStore()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(account)
        }
    }
}
