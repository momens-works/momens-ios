import Combine
import Observation

@Observable
final class SignInViewModel {
    let sideEffect = PassthroughSubject<SignInSideEffect, Never>()

    func onGoogleSignInTap() {
        sideEffect.send(.navigateToSignal)
    }
}
