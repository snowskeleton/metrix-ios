import SwiftUI

struct ErrorsView: View {
    @Environment(Workspace.self) private var workspace
    let app: MetrixApp
    @State private var loader = PagedLoader<AppError>()
    @State private var types = Loader<[ErrorType]>()
    @State private var selectedType: String?

    var body: some View {
        PagedList(loader: loader, retry: load, noun: "Errors", icon: "checkmark.circle") { error in
            NavigationLink(value: error) {
                ErrorRow(error: error)
            }
        } header: {
            ActiveFilters(keys: FilterKey.forErrors)
            if let types = types.value, !types.isEmpty || selectedType != nil {
                Picker("Type", selection: $selectedType) {
                    Text("All").tag(String?.none)
                    ForEach(types) { type in
                        Text("\(type.type) (\(type.count.formatted()))").tag(type.type as String?)
                    }
                    // Keep the choice listed when another filter leaves none of its errors.
                    if let selectedType, !types.contains(where: { $0.type == selectedType }) {
                        Text("\(selectedType) (0)").tag(selectedType as String?)
                    }
                }
            }
        }
        .appToolbar(app, subtitle: workspace.filters.subtitle)
        .toolbar {
            ToolbarItem(placement: .primaryAction) { FilterMenu() }
        }
        .navigationDestination(for: AppError.self) { ErrorDetailView(error: $0) }
        .navigationDestination(for: SessionLink.self) { SessionDetailView(app: app, link: $0) }
        .task(id: ErrorsRequest(filters: workspace.filters, type: selectedType)) { await load() }
        .refreshable { await load() }
    }

    private func load() async {
        let client = workspace.client
        let query = workspace.filters.query(supporting: FilterKey.forErrors)
        var listQuery = query
        listQuery["errorType"] = selectedType
        async let list: Void = loader.start { [listQuery] in
            try await client.errors(app: app.id, offset: $0, query: listQuery)
        }
        async let counts: Void = types.load { try await client.errorTypes(app: app.id, query: query) }
        _ = await (list, counts)
    }
}
