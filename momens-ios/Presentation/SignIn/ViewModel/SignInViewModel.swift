import Combine
import Observation

@Observable
final class SignInViewModel {
    private(set) var uiState: UiState<Void> = .empty
    let sideEffect = PassthroughSubject<SignInSideEffect, Never>()

    private let googleSignInLauncher: GoogleSignInLauncher
    private let signInRepository: SignInRepository
    private let onboardingStore: OnboardingStore

    init(
        googleSignInLauncher: GoogleSignInLauncher,
        signInRepository: SignInRepository,
        onboardingStore: OnboardingStore
    ) {
        self.googleSignInLauncher = googleSignInLauncher
        self.signInRepository = signInRepository
        self.onboardingStore = onboardingStore
    }

    func onGoogleSignInTap() async {
        if case .loading = uiState { return }
        uiState = .loading

        do {
            let idToken = try await googleSignInLauncher.launch()
            try await signInRepository.signInWithGoogle(idToken: idToken)
            uiState = .success(())
            sideEffect.send(onboardingStore.hasSeenOnboarding() ? .navigateToSignal : .navigateToOnboarding)
        } catch SocialSignInError.cancelled {
            uiState = .empty
        } catch {
            uiState = .failure
            sideEffect.send(.showError(message: "로그인에 실패했습니다. 잠시 후 다시 시도해 주세요."))
        }
    }
}
