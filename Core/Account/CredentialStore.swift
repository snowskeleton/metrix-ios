import Foundation
import Security

/// Keeps the credentials in the Keychain, on this device only. The widgets read them too: both have the app's own
/// Keychain group in `Metrix.entitlements`.
struct CredentialStore: Sendable {
    var service = "net.snowskeleton.metrix.credentials"

    private var base: [CFString: Any] {
        [kSecClass: kSecClassGenericPassword, kSecAttrService: service, kSecAttrAccount: "account"]
    }

    func load() -> Credentials? {
        try? read()
    }

    /// Nil when nobody is signed in. Throws when that can't be told, such as before the first unlock after a restart.
    func read() throws -> Credentials? {
        var query = base
        query[kSecReturnData] = true
        var result: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        if status == errSecItemNotFound { return nil }
        guard status == errSecSuccess, let data = result as? Data else { throw KeychainError(status: status) }
        return try? JSONDecoder().decode(Credentials.self, from: data)
    }

    /// Replaces what's stored in one step, so there's never a moment without a token to come back to.
    func save(_ credentials: Credentials) throws {
        let values: [CFString: Any] = [
            kSecValueData: try JSONEncoder().encode(credentials),
            kSecAttrAccessible: kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly,
        ]
        var status = SecItemUpdate(base as CFDictionary, values as CFDictionary)
        if status == errSecItemNotFound {
            status = SecItemAdd(base.merging(values) { $1 } as CFDictionary, nil)
        }
        guard status == errSecSuccess else { throw KeychainError(status: status) }
    }

    func clear() {
        SecItemDelete(base as CFDictionary)
    }
}
