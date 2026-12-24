extension Filters {
    var subtitle: String {
        buildMode == .debug ? "\(period.rawValue) · Debug" : period.rawValue
    }
}
