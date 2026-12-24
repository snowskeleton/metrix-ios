import Foundation

/// A flag being created or edited.
struct FlagDraft: Identifiable {
    let id = UUID()
    var key = ""
    var value = "true"
    /// A flag's key can't change once it exists.
    let isNew: Bool

    init() {
        isNew = true
    }

    init(flag: FeatureFlag) {
        key = flag.key
        value = flag.value
        isNew = false
    }
}
