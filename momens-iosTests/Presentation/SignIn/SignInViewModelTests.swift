import Combine
@testable import momens_ios
import XCTest

final class SignInViewModelTests: XCTestCase {
    private var effects: [SignInSideEffect] = []
    private var cancellables = Set<AnyCancellable>()

    override func setUp() {
        super.setUp()
        effects = []
        cancellables = []
    }

    func testSuccessNavigatesToOnboardingWhenNotSeen() async {
        let repository = FakeSignInRepository()
        let viewModel = makeViewModel(
            launcher: FakeGoogleSignInLauncher(result: .success("id-token")),
            repository: repository,
            hasSeenOnboarding: false
        )

        await viewModel.onGoogleSignInTap()

        XCTAssertEqual(repository.receivedIdTokens, ["id-token"])
        XCTAssertNotNil(viewModel.uiState.data)
        XCTAssertEqual(effects, [.navigateToOnboarding])
    }

    func testSuccessNavigatesToSignalWhenOnboardingSeen() async {
        let viewModel = makeViewModel(
            launcher: FakeGoogleSignInLauncher(result: .success("id-token")),
            repository: FakeSignInRepository(),
            hasSeenOnboarding: true
        )

        await viewModel.onGoogleSignInTap()

        XCTAssertEqual(effects, [.navigateToSignal])
    }

    func testCancelReturnsToEmptyWithoutSideEffect() async {
        let repository = FakeSignInRepository()
        let viewModel = makeViewModel(
            launcher: FakeGoogleSignInLauncher(result: .failure(SocialSignInError.cancelled)),
            repository: repository,
            hasSeenOnboarding: false
        )

        await viewModel.onGoogleSignInTap()

        XCTAssertTrue(repository.receivedIdTokens.isEmpty)
        XCTAssertTrue(effects.isEmpty)
        guard case .empty = viewModel.uiState else { return XCTFail("expected empty") }
    }

    func testGoogleFailureShowsError() async {
        let viewModel = makeViewModel(
            launcher: FakeGoogleSignInLauncher(result: .failure(GoogleSignInError.missingConfiguration)),
            repository: FakeSignInRepository(),
            hasSeenOnboarding: false
        )

        await viewModel.onGoogleSignInTap()

        guard case .failure = viewModel.uiState else { return XCTFail("expected failure") }
        XCTAssertEqual(effects.count, 1)
        guard case .showError = effects.first else { return XCTFail("expected showError") }
    }

    func testServerFailureShowsError() async {
        let repository = FakeSignInRepository(error: APIError.server(statusCode: 500))
        let viewModel = makeViewModel(
            launcher: FakeGoogleSignInLauncher(result: .success("id-token")),
            repository: repository,
            hasSeenOnboarding: false
        )

        await viewModel.onGoogleSignInTap()

        guard case .failure = viewModel.uiState else { return XCTFail("expected failure") }
        guard case .showError = effects.first else { return XCTFail("expected showError") }
    }

    private func makeViewModel(
        launcher: GoogleSignInLauncher,
        repository: SignInRepository,
        hasSeenOnboarding: Bool
    ) -> SignInViewModel {
        let viewModel = SignInViewModel(
            googleSignInLauncher: launcher,
            signInRepository: repository,
            onboardingStore: FakeOnboardingStore(hasSeen: hasSeenOnboarding)
        )
        viewModel.sideEffect
            .sink { [weak self] in self?.effects.append($0) }
            .store(in: &cancellables)
        return viewModel
    }
}
