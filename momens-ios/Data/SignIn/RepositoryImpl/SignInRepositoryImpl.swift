struct SignInRepositoryImpl: SignInRepository {
    private let remoteDataSource: SignInRemoteDataSource
    private let tokenStore: TokenStore
    private let googleSignInLauncher: GoogleSignInLauncher

    init(
        remoteDataSource: SignInRemoteDataSource,
        tokenStore: TokenStore,
        googleSignInLauncher: GoogleSignInLauncher
    ) {
        self.remoteDataSource = remoteDataSource
        self.tokenStore = tokenStore
        self.googleSignInLauncher = googleSignInLauncher
    }

    func signInWithGoogle(idToken: String) async throws {
        let response = try await remoteDataSource.postGoogleToken(
            request: SignInTokenRequest(idToken: idToken, device: DeviceInfo.modelIdentifier)
        )
        try tokenStore.save(accessToken: response.accessToken, refreshToken: response.refreshToken)
    }

    func refreshSession() async throws {
        guard let refreshToken = tokenStore.refreshToken, !refreshToken.value.isEmpty else {
            tokenStore.clear()
            throw SessionError.missingRefreshToken
        }

        do {
            let request = TokenRefreshRequest(refreshToken: refreshToken)
            let response = try await remoteDataSource.postRefresh(request: request)
            try tokenStore.save(accessToken: response.accessToken, refreshToken: response.refreshToken)
        } catch {
            if case APIError.unauthorized = error {
                tokenStore.clear()
            }
            throw error
        }
    }

    func signOut() {
        googleSignInLauncher.clearCredentialState()
        tokenStore.clear()
    }
}
