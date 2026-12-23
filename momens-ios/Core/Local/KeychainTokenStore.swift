import Foundation
import Security

nonisolated final class KeychainTokenStore: TokenStore, @unchecked Sendable {
    private struct Session: Codable {
        let accessToken: AccessToken
        let refreshToken: RefreshToken
    }

    private enum Account {
        static let session = "session"
        static let legacyAccessToken = "access_token"
        static let legacyRefreshToken = "refresh_token"
    }

    private let service: String

    init(service: String = "com.momens.momens-ios.auth") {
        self.service = service
    }

    var accessToken: AccessToken? {
        readSession()?.accessToken
    }

    var refreshToken: RefreshToken? {
        readSession()?.refreshToken
    }

    func save(accessToken: AccessToken, refreshToken: RefreshToken) throws {
        let session = Session(accessToken: accessToken, refreshToken: refreshToken)
        guard let data = try? JSONEncoder().encode(session) else {
            throw TokenStoreError.saveFailed(status: errSecParam)
        }
        try write(data, account: Account.session)
    }

    func clear() {
        delete(account: Account.session)
        delete(account: Account.legacyAccessToken)
        delete(account: Account.legacyRefreshToken)
    }

    private func baseQuery(account: String) -> [String: Any] {
        [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]
    }

    private func readSession() -> Session? {
        var query = baseQuery(account: Account.session)
        query[kSecReturnData as String] = true
        query[kSecMatchLimit as String] = kSecMatchLimitOne

        var result: AnyObject?
        guard
            SecItemCopyMatching(query as CFDictionary, &result) == errSecSuccess,
            let data = result as? Data
        else {
            return nil
        }
        return try? JSONDecoder().decode(Session.self, from: data)
    }

    private func write(_ data: Data, account: String) throws {
        let updateStatus = SecItemUpdate(
            baseQuery(account: account) as CFDictionary,
            [kSecValueData as String: data] as CFDictionary
        )

        switch updateStatus {
        case errSecSuccess:
            return
        case errSecItemNotFound:
            var query = baseQuery(account: account)
            query[kSecValueData as String] = data
            query[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
            let addStatus = SecItemAdd(query as CFDictionary, nil)
            guard addStatus == errSecSuccess else {
                throw TokenStoreError.saveFailed(status: addStatus)
            }
        default:
            throw TokenStoreError.saveFailed(status: updateStatus)
        }
    }

    private func delete(account: String) {
        SecItemDelete(baseQuery(account: account) as CFDictionary)
    }
}
