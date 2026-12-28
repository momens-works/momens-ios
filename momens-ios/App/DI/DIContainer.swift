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

// MARK: - Brief

extension DIContainer {
    func makeBriefViewModel() -> BriefViewModel {
        BriefViewModel()
    }
}
