/// Starts and stops the live view's refreshing.
struct LiveRequest: Equatable {
    let buildMode: BuildMode
    let isActive: Bool
}
