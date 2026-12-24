/// Everything that makes the error list load again when it changes.
struct ErrorsRequest: Equatable {
    let filters: Filters
    let type: String?
}
