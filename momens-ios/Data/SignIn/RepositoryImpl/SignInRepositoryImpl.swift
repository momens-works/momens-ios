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
        tokenStore.save(accessToken: response.accessToken, refreshToken: response.refreshToken)
    }

    func signOut() {
        googleSignInLauncher.clearCredentialState()
        tokenStore.clear()
    }
}
