import Foundation
import Security

/// Keeps the credentials in the Keychain, on this device only.
struct CredentialStore: Sendable {
    var service = "net.snowskeleton.metrix.credentials"

    private var base: [CFString: Any] {
        [kSecClass: kSecClassGenericPassword, kSecAttrService: service, kSecAttrAccount: "account"]
    }

    func load() -> Credentials? {
        var query = base
        query[kSecReturnData] = true
        var result: CFTypeRef?
        guard SecItemCopyMatching(query as CFDictionary, &result) == errSecSuccess, let data = result as? Data else { return nil }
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
