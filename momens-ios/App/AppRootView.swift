import SwiftUI

struct AppRootView: View {
    @Environment(AppCoordinator.self) private var appCoordinator
    let container: DIContainer

    var body: some View {
        switch appCoordinator.state {
        case .splash:
            SplashView(
                viewModel: container.makeSplashViewModel(),
                onNavigateToSignIn: appCoordinator.moveToSignIn,
                onNavigateToSignal: appCoordinator.moveToMain
            )

        case .signIn:
            SignInView(
                viewModel: container.makeSignInViewModel(),
                onNavigateToOnboarding: appCoordinator.moveToOnboarding,
                onNavigateToSignal: appCoordinator.moveToMain
            )

        case .onboarding:
            OnboardingView(
                viewModel: container.makeOnboardingViewModel(),
                onNavigateToSignal: appCoordinator.moveToMain
            )

        case .main:
            MainTabView(container: container)
        }
    }
}
