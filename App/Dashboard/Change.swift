/// How a number moved against the previous period.
enum Change: Equatable {
    case none
    case up(Double)
    case down(Double)
    case same

    init(from previous: Double, to current: Double) {
        guard previous != 0 else {
            self = .none
            return
        }
        let change = (current - previous) / previous
        // Anything that would read as 0% counts as no change.
        self = abs(change) < 0.005 ? .same : change > 0 ? .up(change) : .down(-change)
    }
}
