final class DIContainer {
    lazy var googleSignInLauncher: GoogleSignInLauncher = GIDGoogleSignInLauncher()
    lazy var tokenStore: TokenStore = {
        let store = KeychainTokenStore()
        FirstLaunchTokenCleaner().clearStaleSessionIfNeeded(in: store)
        return store
    }()
    lazy var onboardingStore: OnboardingStore = UserDefaultsOnboardingStore()
    lazy var tokenRefresher: any TokenRefreshing = TokenRefresher { [unowned self] in
        await self.refreshSession()
    }

    lazy var apiClient = APIClient(baseURL: AppConfig.baseURL, tokenStore: tokenStore, refresher: tokenRefresher)

    lazy var signInRepository: SignInRepository = SignInRepositoryImpl(
        remoteDataSource: SignInRemoteDataSourceImpl(apiClient: apiClient),
        tokenStore: tokenStore,
        googleSignInLauncher: googleSignInLauncher
    )
}

// MARK: - Splash

extension DIContainer {
    func makeSplashViewModel() -> SplashViewModel {
        SplashViewModel(signInRepository: signInRepository)
    }
}

// MARK: - SignIn

extension DIContainer {
    func makeSignInViewModel() -> SignInViewModel {
        SignInViewModel(
            googleSignInLauncher: googleSignInLauncher,
            signInRepository: signInRepository,
            onboardingStore: onboardingStore
        )
    }
}

// MARK: - Token Refresh

extension DIContainer {
    fileprivate func refreshSession() async -> Bool {
        do {
            try await signInRepository.refreshSession()
            return true
        } catch {
            return false
        }
    }
}
