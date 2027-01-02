final class DIContainer {}

// MARK: - Splash

extension DIContainer {
    func makeSplashViewModel() -> SplashViewModel {
        SplashViewModel()
    }
}

// MARK: - SignIn

extension DIContainer {
    func makeSignInViewModel() -> SignInViewModel {
        SignInViewModel()
    }
}

// MARK: - Onboarding

extension DIContainer {
    func makeOnboardingViewModel() -> OnboardingViewModel {
        OnboardingViewModel()
    }
}
