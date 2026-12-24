struct LiveData: Sendable {
    let locations: [LiveLocation]
    let sessions: [Session]

    var users: Int { locations.reduce(0) { $0 + $1.users } }
}
