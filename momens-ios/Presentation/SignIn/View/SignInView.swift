import SwiftUI

struct SignInView: View {
    @State private var viewModel: SignInViewModel
    @State private var toastMessage: String?
    private let onNavigateToOnboarding: () -> Void
    private let onNavigateToSignal: () -> Void

    init(
        viewModel: SignInViewModel,
        onNavigateToOnboarding: @escaping () -> Void,
        onNavigateToSignal: @escaping () -> Void
    ) {
        _viewModel = State(initialValue: viewModel)
        self.onNavigateToOnboarding = onNavigateToOnboarding
        self.onNavigateToSignal = onNavigateToSignal
    }

    private var isLoading: Bool {
        if case .loading = viewModel.uiState { return true }
        return false
    }

    var body: some View {
        SignInScreen(
            isGoogleLoginEnabled: !isLoading,
            onGoogleLoginTap: { Task { await viewModel.onGoogleSignInTap() } }
        )
        .onReceive(viewModel.sideEffect) { sideEffect in
            switch sideEffect {
            case .navigateToOnboarding:
                onNavigateToOnboarding()

            case .navigateToSignal:
                onNavigateToSignal()

            case .showError(let message):
                toastMessage = message
            }
        }
        .overlay(alignment: .bottom) {
            if let toastMessage {
                MomensToast(type: .default, title: toastMessage)
                    .padding(.horizontal, 20)
                    .padding(.bottom, 120)
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.2), value: toastMessage)
        .task(id: toastMessage) {
            guard toastMessage != nil else { return }
            do {
                try await Task.sleep(for: .seconds(2))
            } catch {
                return
            }
            toastMessage = nil
        }
    }
}
