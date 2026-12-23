protocol SignInRemoteDataSource {
    func postGoogleToken(request: SignInTokenRequest) async throws -> TokenResponse
    func postRefresh(request: TokenRefreshRequest) async throws -> TokenRefreshResponse
}
