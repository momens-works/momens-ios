@testable import momens_ios
import XCTest

final class SignInRepositoryTests: XCTestCase {
    func testSignInSavesTokensAndSendsIdToken() async throws {
        let remote = FakeRemoteDataSource(
            result: .success(TokenResponse(accessToken: "a", refreshToken: "r", tokenType: "Bearer", expiresIn: 3600))
        )
        let tokenStore = FakeTokenStore()
        let repository = makeRepository(remote: remote, tokenStore: tokenStore)

        try await repository.signInWithGoogle(idToken: "id-token")

        XCTAssertEqual(remote.requests.first?.idToken, "id-token")
        XCTAssertFalse(remote.requests.first?.device.isEmpty ?? true)
        XCTAssertEqual(tokenStore.accessToken, "a")
        XCTAssertEqual(tokenStore.refreshToken, "r")
    }

    func testSignInFailureDoesNotSaveTokens() async {
        let remote = FakeRemoteDataSource(result: .failure(APIError.server(statusCode: 500)))
        let tokenStore = FakeTokenStore()
        let repository = makeRepository(remote: remote, tokenStore: tokenStore)

        do {
            try await repository.signInWithGoogle(idToken: "id-token")
            XCTFail("expected error")
        } catch {
            XCTAssertNil(tokenStore.accessToken)
        }
    }

    func testSignOutClearsTokens() {
        let tokenStore = FakeTokenStore(accessToken: "a", refreshToken: "r")
        let repository = makeRepository(
            remote: FakeRemoteDataSource(result: .failure(APIError.invalidURL)),
            tokenStore: tokenStore
        )

        repository.signOut()

        XCTAssertNil(tokenStore.accessToken)
        XCTAssertNil(tokenStore.refreshToken)
    }

    func testRefreshSessionSavesNewTokens() async throws {
        let remote = FakeRemoteDataSource(
            result: .failure(APIError.invalidURL),
            refreshResult: .success(TokenRefreshResponse(accessToken: "new-a", refreshToken: "new-r"))
        )
        let tokenStore = FakeTokenStore(accessToken: "a", refreshToken: "r")
        let repository = makeRepository(remote: remote, tokenStore: tokenStore)

        try await repository.refreshSession()

        XCTAssertEqual(remote.refreshRequests.map(\.refreshToken), ["r"])
        XCTAssertEqual(tokenStore.accessToken, "new-a")
        XCTAssertEqual(tokenStore.refreshToken, "new-r")
    }

    func testRefreshSessionWithoutRefreshTokenThrowsAndClears() async {
        let remote = FakeRemoteDataSource(result: .failure(APIError.invalidURL))
        let tokenStore = FakeTokenStore(accessToken: "a", refreshToken: nil)
        let repository = makeRepository(remote: remote, tokenStore: tokenStore)

        do {
            try await repository.refreshSession()
            XCTFail("expected error")
        } catch {
            guard case SessionError.missingRefreshToken = error else { return XCTFail("unexpected \(error)") }
            XCTAssertTrue(remote.refreshRequests.isEmpty)
            XCTAssertNil(tokenStore.accessToken)
        }
    }

    func testRefreshSessionUnauthorizedClearsTokens() async {
        let remote = FakeRemoteDataSource(
            result: .failure(APIError.invalidURL),
            refreshResult: .failure(APIError.unauthorized())
        )
        let tokenStore = FakeTokenStore(accessToken: "a", refreshToken: "r")
        let repository = makeRepository(remote: remote, tokenStore: tokenStore)

        do {
            try await repository.refreshSession()
            XCTFail("expected error")
        } catch {
            XCTAssertNil(tokenStore.accessToken)
            XCTAssertNil(tokenStore.refreshToken)
        }
    }

    func testRefreshSessionNetworkFailureKeepsTokens() async {
        let remote = FakeRemoteDataSource(
            result: .failure(APIError.invalidURL),
            refreshResult: .failure(APIError.server(statusCode: 503))
        )
        let tokenStore = FakeTokenStore(accessToken: "a", refreshToken: "r")
        let repository = makeRepository(remote: remote, tokenStore: tokenStore)

        do {
            try await repository.refreshSession()
            XCTFail("expected error")
        } catch {
            XCTAssertEqual(tokenStore.accessToken, "a")
            XCTAssertEqual(tokenStore.refreshToken, "r")
        }
    }

    private func makeRepository(remote: FakeRemoteDataSource, tokenStore: TokenStore) -> SignInRepositoryImpl {
        SignInRepositoryImpl(
            remoteDataSource: remote,
            tokenStore: tokenStore,
            googleSignInLauncher: FakeGoogleSignInLauncher(result: .success("unused"))
        )
    }
}

private final class FakeRemoteDataSource: SignInRemoteDataSource {
    private(set) var requests: [SignInTokenRequest] = []
    private(set) var refreshRequests: [TokenRefreshRequest] = []
    private let result: Result<TokenResponse, Error>
    private let refreshResult: Result<TokenRefreshResponse, Error>

    init(
        result: Result<TokenResponse, Error>,
        refreshResult: Result<TokenRefreshResponse, Error> = .failure(APIError.invalidURL)
    ) {
        self.result = result
        self.refreshResult = refreshResult
    }

    func postRefresh(request: TokenRefreshRequest) async throws -> TokenRefreshResponse {
        refreshRequests.append(request)
        return try refreshResult.get()
    }

    func postGoogleToken(request: SignInTokenRequest) async throws -> TokenResponse {
        requests.append(request)
        return try result.get()
    }
}
