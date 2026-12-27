/// The server's error envelope: `{"error": {"code", "message"}}`.
struct APIErrorBody: Decodable {
    struct Detail: Decodable {
        let code: String
        let message: String
    }

    let error: Detail
}
