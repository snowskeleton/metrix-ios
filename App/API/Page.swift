/// One page of a longer list, with the length of the whole list.
struct Page<Item: Sendable>: Sendable {
    let items: [Item]
    let total: Int
}
