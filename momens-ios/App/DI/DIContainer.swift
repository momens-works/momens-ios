final class DIContainer {
    lazy var googleSignInLauncher: GoogleSignInLauncher = GIDGoogleSignInLauncher()
    lazy var tokenStore: TokenStore = KeychainTokenStore()
    lazy var onboardingStore: OnboardingStore = UserDefaultsOnboardingStore()
    lazy var apiClient = APIClient(baseURL: AppConfig.baseURL, tokenStore: tokenStore)

    lazy var signInRepository: SignInRepository = SignInRepositoryImpl(
        remoteDataSource: SignInRemoteDataSourceImpl(apiClient: apiClient),
        tokenStore: tokenStore,
        googleSignInLauncher: googleSignInLauncher
    )
}

// MARK: - Splash

extension DIContainer {
    func makeSplashViewModel() -> SplashViewModel {
        SplashViewModel()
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
