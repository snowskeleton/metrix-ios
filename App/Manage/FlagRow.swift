import SwiftUI

struct FlagRow: View {
    let flag: FeatureFlag

    var body: some View {
        VStack(alignment: .leading) {
            Text(flag.key).bold()
            Text(flag.value.isEmpty ? "(empty)" : flag.value)
            Text("Updated \(flag.updatedAt.asDate, format: .relative(presentation: .named))")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(.rect)
    }
}
