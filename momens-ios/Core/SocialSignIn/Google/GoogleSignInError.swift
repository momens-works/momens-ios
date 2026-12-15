enum GoogleSignInError: Error {
    case cancelled
    case missingConfiguration
    case missingPresentingViewController
    case missingIdToken
    case failed(Error)
}
