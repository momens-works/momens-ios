import Foundation
import Security

nonisolated final class KeychainTokenStore: TokenStore, @unchecked Sendable {
    private enum Account {
        static let accessToken = "access_token"
        static let refreshToken = "refresh_token"
    }

    private let service: String

    init(service: String = "com.momens.momens-ios.auth") {
        self.service = service
    }

    var accessToken: String? {
        read(account: Account.accessToken)
    }

    var refreshToken: String? {
        read(account: Account.refreshToken)
    }

    func save(accessToken: String, refreshToken: String) {
        write(accessToken, account: Account.accessToken)
        write(refreshToken, account: Account.refreshToken)
    }

    func clear() {
        delete(account: Account.accessToken)
        delete(account: Account.refreshToken)
    }

    private func baseQuery(account: String) -> [String: Any] {
        [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]
    }

    private func read(account: String) -> String? {
        var query = baseQuery(account: account)
        query[kSecReturnData as String] = true
        query[kSecMatchLimit as String] = kSecMatchLimitOne

        var result: AnyObject?
        guard
            SecItemCopyMatching(query as CFDictionary, &result) == errSecSuccess,
            let data = result as? Data
        else {
            return nil
        }
        return String(data: data, encoding: .utf8)
    }

    private func write(_ value: String, account: String) {
        let data = Data(value.utf8)
        let status = SecItemUpdate(
            baseQuery(account: account) as CFDictionary,
            [kSecValueData as String: data] as CFDictionary
        )

        guard status == errSecItemNotFound else { return }

        var query = baseQuery(account: account)
        query[kSecValueData as String] = data
        query[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlock
        SecItemAdd(query as CFDictionary, nil)
    }

    private func delete(account: String) {
        SecItemDelete(baseQuery(account: account) as CFDictionary)
    }
}
