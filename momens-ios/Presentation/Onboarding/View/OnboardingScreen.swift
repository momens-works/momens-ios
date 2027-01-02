import SwiftUI

struct OnboardingScreen: View {
    let uiState: OnboardingUiState
    let onNextTap: () -> Void

    var body: some View {
        OnboardingSignalContent(signals: uiState.signals)
            .overlay(alignment: .bottom) {
                MomensMainTabBar(selectedTab: .signal, onTabClick: { _ in })
                    .padding(.bottom, 12)
                    .allowsHitTesting(false)
            }
            .overlayPreferenceValue(CoachmarkTargetKey.self) { targets in
                CoachmarkOverlay(step: uiState.step, targets: targets, onNextTap: onNextTap)
                    .id(uiState.step)
                    .transaction { $0.animation = nil }
            }
    }
}

private struct OnboardingScreenPreview: View {
    @State private var uiState = OnboardingUiState.fake

    var body: some View {
        OnboardingScreen(
            uiState: uiState,
            onNextTap: {
                uiState.step = uiState.step == .signalTitle ? .signalCard : .signalTitle
            }
        )
    }
}

#Preview("OnboardingScreen") {
    OnboardingScreenPreview()
}
