struct ErrorsResponse: Decodable {
    let errors: [AppError]
    let total: Int
}
