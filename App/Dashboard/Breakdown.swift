/// Loaded values together with what they're values of, so a row never pairs with a newly picked dimension.
struct Breakdown: Sendable {
    let dimension: Dimension
    let values: [TopValue]
}
