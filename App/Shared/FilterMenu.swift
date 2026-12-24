import SwiftUI

struct FilterMenu: View {
    @Environment(Workspace.self) private var workspace
    var showsPeriod = true

    var body: some View {
        @Bindable var workspace = workspace
        Menu("Filters", systemImage: "line.3.horizontal.decrease") {
            if showsPeriod {
                Picker("Period", selection: $workspace.filters.period) {
                    ForEach(Period.allCases) { Text($0.rawValue).tag($0) }
                }
            }
            Picker("Builds", selection: $workspace.filters.buildMode) {
                ForEach(BuildMode.allCases) { Text($0.title).tag($0) }
            }
        }
    }
}
