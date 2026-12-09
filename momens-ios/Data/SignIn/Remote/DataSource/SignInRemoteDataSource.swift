protocol SignInRemoteDataSource {
    func postGoogleToken(request: SignInTokenRequest) async throws -> TokenResponse
}
