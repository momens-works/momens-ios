import SwiftUI

struct SignInView: View {
    @State private var viewModel: SignInViewModel
    @State private var errorMessage: String?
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
                errorMessage = message
            }
        }
        .alert(
            errorMessage ?? "",
            isPresented: Binding(
                get: { errorMessage != nil },
                set: { if !$0 { errorMessage = nil } }
            )
        ) {
            Button("확인", role: .cancel) {}
        }
    }
}
