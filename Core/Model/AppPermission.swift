/// The per-app permissions the app's editing screens depend on.
enum AppPermission: String {
    case rename = "app:update"
    /// Also covers replacing the app key.
    case delete = "app:delete"
    case editFlags = "flags:write"
    case readMembers = "members:read"
    case editMembers = "members:write"
}
