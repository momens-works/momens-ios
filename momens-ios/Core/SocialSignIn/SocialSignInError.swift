enum SocialSignInError: Error {
    case cancelled
    case missingCredential
    case failed(Error)
}
