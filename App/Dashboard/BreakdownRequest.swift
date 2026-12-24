/// Everything that makes the breakdown load again when it changes.
struct BreakdownRequest: Equatable {
    let filters: Filters
    let dimension: Dimension
    let refreshes: Int
}
