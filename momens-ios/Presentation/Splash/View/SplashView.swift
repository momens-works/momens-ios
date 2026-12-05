import SwiftUI

struct SplashView: View {
    @State private var viewModel: SplashViewModel
    private let onNavigateToSignIn: () -> Void
    private let onNavigateToSignal: () -> Void

    init(
        viewModel: SplashViewModel,
        onNavigateToSignIn: @escaping () -> Void,
        onNavigateToSignal: @escaping () -> Void
    ) {
        _viewModel = State(initialValue: viewModel)
        self.onNavigateToSignIn = onNavigateToSignIn
        self.onNavigateToSignal = onNavigateToSignal
    }

    var body: some View {
        SplashScreen()
            .onReceive(viewModel.sideEffect) { sideEffect in
                switch sideEffect {
                case .navigateToSignIn:
                    onNavigateToSignIn()

                case .navigateToSignal:
                    onNavigateToSignal()
                }
            }
            .task { await viewModel.checkSession() }
    }
}
