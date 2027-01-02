import Foundation

struct UserDefaultsOnboardingStore: OnboardingStore {
    private static let key = "has_seen_onboarding"

    private let userDefaults: UserDefaults

    init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
    }

    func hasSeenOnboarding() -> Bool {
        userDefaults.bool(forKey: Self.key)
    }

    func saveHasSeenOnboarding(_ hasSeen: Bool) {
        userDefaults.set(hasSeen, forKey: Self.key)
    }
}
