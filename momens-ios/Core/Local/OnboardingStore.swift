protocol OnboardingStore {
    func hasSeenOnboarding() -> Bool
    func saveHasSeenOnboarding(_ hasSeen: Bool)
}
