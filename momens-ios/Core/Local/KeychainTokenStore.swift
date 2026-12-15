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

    var accessToken: AccessToken? {
        read(account: Account.accessToken).map(AccessToken.init)
    }

    var refreshToken: RefreshToken? {
        read(account: Account.refreshToken).map(RefreshToken.init)
    }

    func save(accessToken: AccessToken, refreshToken: RefreshToken) {
        write(accessToken.value, account: Account.accessToken)
        write(refreshToken.value, account: Account.refreshToken)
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
