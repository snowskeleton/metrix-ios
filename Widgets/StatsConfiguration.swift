/// What every widget lets you choose.
protocol StatsConfiguration {
    var app: AppChoice? { get }
    var period: Period { get }
}
