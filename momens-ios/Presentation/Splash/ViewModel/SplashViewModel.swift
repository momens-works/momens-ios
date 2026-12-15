import Combine
import Observation

@Observable
final class SplashViewModel {
    let sideEffect = PassthroughSubject<SplashSideEffect, Never>()

    func checkSession() async {
        do {
            try await Task.sleep(for: .seconds(1.5))
        } catch {
            return
        }
        sideEffect.send(.navigateToSignIn)
    }
}
