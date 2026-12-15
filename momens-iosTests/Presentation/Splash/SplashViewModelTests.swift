import Combine
@testable import momens_ios
import XCTest

final class SplashViewModelTests: XCTestCase {
    private var effects: [SplashSideEffect] = []
    private var cancellables = Set<AnyCancellable>()

    override func setUp() {
        super.setUp()
        effects = []
        cancellables = []
    }

    func testValidSessionNavigatesToSignal() async {
        let viewModel = makeViewModel(repository: FakeSignInRepository())

        await viewModel.checkSession()

        XCTAssertEqual(effects, [.navigateToSignal])
    }

    func testRefreshFailureNavigatesToSignIn() async {
        let viewModel = makeViewModel(repository: FakeSignInRepository(refreshError: SessionError.missingRefreshToken))

        await viewModel.checkSession()

        XCTAssertEqual(effects, [.navigateToSignIn])
    }

    private func makeViewModel(repository: SignInRepository) -> SplashViewModel {
        let viewModel = SplashViewModel(signInRepository: repository, splashDelay: .zero)
        viewModel.sideEffect.sink { [weak self] in self?.effects.append($0) }.store(in: &cancellables)
        return viewModel
    }
}
