import Foundation

nonisolated struct FirstLaunchTokenCleaner {
    private static let key = "has_launched_before"

    private let userDefaults: UserDefaults

    init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
    }

    func clearStaleSessionIfNeeded(in tokenStore: TokenStore) {
        guard !userDefaults.bool(forKey: Self.key) else { return }
        tokenStore.clear()
        userDefaults.set(true, forKey: Self.key)
    }
}
