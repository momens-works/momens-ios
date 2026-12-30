import Combine
import Observation

@Observable
final class OnboardingViewModel {
    private(set) var uiState = OnboardingUiState.fake
    let sideEffect = PassthroughSubject<OnboardingSideEffect, Never>()

    func onNextTap() {
        switch uiState.step {
        case .signalTitle:
            uiState.step = .signalCard

        case .signalCard:
            sideEffect.send(.navigateToSignal)
        }
    }
}
