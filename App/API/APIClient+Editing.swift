/// The endpoints that change things.
extension APIClient {
    func createApp(name: String) async throws -> MetrixApp {
        try await post(["apps"], body: ["name": name])
    }

    func renameApp(_ app: String, to name: String) async throws {
        let _: MetrixApp = try await patch(["apps", app], body: ["name": name])
    }

    func rotateKey(app: String) async throws {
        let _: MetrixApp = try await post(["apps", app, "rotate-key"], body: [String: String]())
    }

    func deleteApp(_ app: String) async throws {
        let _: Acknowledgement = try await delete(["apps", app], query: ["confirm": "true"])
    }

    /// Creates the flag, or changes its value if it exists.
    func setFlag(_ key: String, to value: String, app: String) async throws {
        let _: FeatureFlag = try await put(["apps", app, "flags", key], body: ["value": value])
    }

    func deleteFlag(_ key: String, app: String) async throws {
        let _: Acknowledgement = try await delete(["apps", app, "flags", key])
    }

    func members(app: String) async throws -> [AppMember] {
        let response: MembersResponse = try await get(["apps", app, "members"])
        return response.members
    }

    /// Adds an existing user to the app, or changes their role in it.
    func setMember(email: String, role: AppRole, app: String) async throws {
        let _: AppMember = try await put(["apps", app, "members"], body: ["email": email, "role": role.rawValue])
    }

    func removeMember(_ user: String, app: String) async throws {
        let _: Acknowledgement = try await delete(["apps", app, "members", user])
    }
}
