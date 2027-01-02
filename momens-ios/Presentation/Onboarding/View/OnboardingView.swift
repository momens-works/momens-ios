import SwiftUI

struct OnboardingView: View {
    @State private var viewModel: OnboardingViewModel
    private let onNavigateToSignal: () -> Void

    init(viewModel: OnboardingViewModel, onNavigateToSignal: @escaping () -> Void) {
        _viewModel = State(initialValue: viewModel)
        self.onNavigateToSignal = onNavigateToSignal
    }

    var body: some View {
        OnboardingScreen(uiState: viewModel.uiState, onNextTap: viewModel.onNextTap)
            .onReceive(viewModel.sideEffect) { sideEffect in
                switch sideEffect {
                case .navigateToSignal:
                    onNavigateToSignal()
                }
            }
    }
}
