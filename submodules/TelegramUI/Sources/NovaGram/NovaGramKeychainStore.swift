import Foundation
import Security

/// Minimal Keychain-backed storage for NovaGram secrets.
///
/// Values are stored as generic-password items and are not synchronized to iCloud.
/// This type deliberately has no plaintext fallback.
public final class NovaGramKeychainStore {
    public static let shared = NovaGramKeychainStore()

    public enum StoreError: Error, Equatable {
        case invalidKey
        case itemNotFound
        case encodingFailure
        case keychainFailure(OSStatus)
    }

    private let service: String
    private let access: CFString

    /// `AfterFirstUnlockThisDeviceOnly` supports selected background reads after first unlock
    /// while preventing migration/synchronization to another device.
    /// Use a stricter accessibility class for credentials that never need background access.
    public init(
        service: String = "app.novagram.secure-storage.v1",
        accessibility: CFString = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
    ) {
        self.service = service
        self.access = accessibility
    }

    public func set(_ data: Data, forKey key: String) throws {
        try validate(key)
        let query = baseQuery(forKey: key)
        let attributes: [String: Any] = [
            kSecValueData as String: data,
            kSecAttrAccessible as String: access
        ]

        let updateStatus = SecItemUpdate(query as CFDictionary, attributes as CFDictionary)
        if updateStatus == errSecSuccess { return }
        guard updateStatus == errSecItemNotFound else {
            throw StoreError.keychainFailure(updateStatus)
        }

        var insertQuery = query
        for (attribute, value) in attributes {
            insertQuery[attribute] = value
        }
        let addStatus = SecItemAdd(insertQuery as CFDictionary, nil)
        guard addStatus == errSecSuccess else {
            throw StoreError.keychainFailure(addStatus)
        }
    }

    public func data(forKey key: String) throws -> Data {
        try validate(key)
        var query = baseQuery(forKey: key)
        query[kSecReturnData as String] = true
        query[kSecMatchLimit as String] = kSecMatchLimitOne

        var result: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        if status == errSecItemNotFound { throw StoreError.itemNotFound }
        guard status == errSecSuccess else {
            throw StoreError.keychainFailure(status)
        }
        guard let data = result as? Data else {
            throw StoreError.encodingFailure
        }
        return data
    }

    public func deleteValue(forKey key: String) throws {
        try validate(key)
        let status = SecItemDelete(baseQuery(forKey: key) as CFDictionary)
        guard status == errSecSuccess || status == errSecItemNotFound else {
            throw StoreError.keychainFailure(status)
        }
    }

    /// Deletes every NovaGram secret stored under this service namespace.
    /// This does not touch Telegram's own Keychain items or other app services.
    public func deleteAll() throws {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service
        ]
        let status = SecItemDelete(query as CFDictionary)
        guard status == errSecSuccess || status == errSecItemNotFound else {
            throw StoreError.keychainFailure(status)
        }
    }

    private func baseQuery(forKey key: String) -> [String: Any] {
        return [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key
        ]
    }

    private func validate(_ key: String) throws {
        guard !key.isEmpty, key.utf8.count <= 256,
              key.rangeOfCharacter(from: .controlCharacters) == nil else {
            throw StoreError.invalidKey
        }
    }
}