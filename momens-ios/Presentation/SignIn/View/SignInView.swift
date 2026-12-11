import SwiftUI

struct SignInView: View {
    @State private var viewModel: SignInViewModel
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

    var body: some View {
        SignInScreen(isGoogleLoginEnabled: true, onGoogleLoginTap: viewModel.onGoogleSignInTap)
            .onReceive(viewModel.sideEffect) { sideEffect in
                switch sideEffect {
                case .navigateToOnboarding:
                    onNavigateToOnboarding()

                case .navigateToSignal:
                    onNavigateToSignal()
                }
            }
    }
}
