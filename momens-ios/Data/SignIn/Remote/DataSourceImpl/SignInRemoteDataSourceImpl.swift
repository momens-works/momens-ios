struct SignInRemoteDataSourceImpl: SignInRemoteDataSource {
    private let apiClient: APIClient

    init(apiClient: APIClient) {
        self.apiClient = apiClient
    }

    func postGoogleToken(request: SignInTokenRequest) async throws -> TokenResponse {
        try await apiClient.request(SignInAPI.googleToken(request))
    }

    func postRefresh(request: TokenRefreshRequest) async throws -> TokenRefreshResponse {
        try await apiClient.request(SignInAPI.refresh(request))
    }
}
