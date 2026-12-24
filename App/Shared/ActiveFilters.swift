import SwiftUI

/// The filters in effect as chips; tapping one removes it.
struct ActiveFilters: View {
    @Environment(Workspace.self) private var workspace
    /// The dimensions this screen's data can be filtered by. Others would have no effect, so they aren't shown.
    var keys = FilterKey.allCases

    var body: some View {
        let active = keys.filter { workspace.filters.values[$0] != nil }
        if !active.isEmpty {
            ScrollView(.horizontal) {
                HStack {
                    ForEach(active) { key in
                        FilterChip(key: key, value: workspace.filters.values[key] ?? "") {
                            workspace.filters.values[key] = nil
                        }
                    }
                }
            }
            .scrollIndicators(.hidden)
        }
    }
}
