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
    private let result: Result<TokenResponse, Error>

    init(result: Result<TokenResponse, Error>) {
        self.result = result
    }

    func postGoogleToken(request: SignInTokenRequest) async throws -> TokenResponse {
        requests.append(request)
        return try result.get()
    }
}
