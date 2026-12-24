import SwiftUI

struct ErrorRow: View {
    let error: AppError

    var body: some View {
        VStack(alignment: .leading) {
            HStack(alignment: .firstTextBaseline) {
                Text(error.type).bold()
                if error.isFatal {
                    Text("Fatal")
                        .font(.footnote.bold())
                        .foregroundStyle(.red)
                }
                Spacer()
                Text(error.ts.asDate, format: .relative(presentation: .numeric, unitsStyle: .narrow))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Text(error.message)
                .lineLimit(2)
            Text("\(error.osName) \(error.osVersion) · v\(error.appVersion.isEmpty ? "?" : error.appVersion)")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .combine)
    }
}
