import SwiftUI

struct MemberRow: View {
    let member: AppMember
    let canEdit: Bool
    let setRole: (AppRole) -> Void

    var body: some View {
        HStack {
            VStack(alignment: .leading) {
                Text(member.name.isEmpty ? member.email : member.name)
                if !member.name.isEmpty {
                    Text(member.email)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
            Spacer()
            if canEdit {
                Menu(member.role.title) {
                    ForEach(AppRole.allCases) { role in
                        Button(role.title) { setRole(role) }
                            .disabled(role == member.role)
                    }
                }
            } else {
                Text(member.role.title)
                    .foregroundStyle(.secondary)
            }
        }
    }
}
