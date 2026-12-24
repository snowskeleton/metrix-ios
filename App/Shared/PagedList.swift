import SwiftUI

/// A list that loads its next page when its end comes into view.
struct PagedList<Item: Identifiable & Sendable, Row: View, Header: View>: View where Item.ID: Sendable {
    let loader: PagedLoader<Item>
    let retry: () async -> Void
    /// What the items are called, such as "Sessions".
    let noun: String
    let icon: String
    @ViewBuilder let row: (Item) -> Row
    @ViewBuilder let header: Header

    var body: some View {
        if let items = loader.items {
            List {
                header
                if let message = loader.errorMessage {
                    ErrorBanner(message: message)
                }
                Section {
                    if items.isEmpty {
                        ContentUnavailableView("No \(noun)", systemImage: icon, description: Text("Nothing in this period matches."))
                    }
                    ForEach(items) { row($0) }
                    if loader.hasMore {
                        if loader.errorMessage == nil {
                            ProgressView()
                                .frame(maxWidth: .infinity)
                                // A new identity per page, so the task runs again if the spinner never left the screen.
                                .id(items.count)
                                .task { await loader.loadMore() }
                        } else {
                            Button("Load More") { Task { await loader.loadMore() } }
                        }
                    }
                } header: {
                    if !items.isEmpty { Text("\(loader.total.formatted()) \(noun)") }
                }
            }
        } else if let message = loader.errorMessage {
            FailureView(message: message, retry: retry)
        } else {
            ProgressView()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}
