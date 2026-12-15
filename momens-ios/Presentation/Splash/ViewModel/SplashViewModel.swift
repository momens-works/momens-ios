import Combine
import Observation

@Observable
final class SplashViewModel {
    let sideEffect = PassthroughSubject<SplashSideEffect, Never>()

    private let signInRepository: SignInRepository
    private let splashDelay: Duration

    init(signInRepository: SignInRepository, splashDelay: Duration = .seconds(1.5)) {
        self.signInRepository = signInRepository
        self.splashDelay = splashDelay
    }

    func checkSession() async {
        do {
            try await Task.sleep(for: splashDelay)
        } catch {
            return
        }

        do {
            try await signInRepository.refreshSession()
            sideEffect.send(.navigateToSignal)
        } catch {
            sideEffect.send(.navigateToSignIn)
        }
    }
}
