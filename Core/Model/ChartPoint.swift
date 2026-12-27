import Foundation

struct ChartPoint: Identifiable, Equatable, Sendable {
    let date: Date
    let value: Int

    var id: Date { date }
}
