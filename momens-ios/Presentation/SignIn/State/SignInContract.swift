enum SignInSideEffect: Equatable {
    case navigateToOnboarding
    case navigateToSignal
    case showError(message: String)
}
