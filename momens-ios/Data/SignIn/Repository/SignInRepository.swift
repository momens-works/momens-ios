enum SessionError: Error {
    case missingRefreshToken
}

protocol SignInRepository {
    func signInWithGoogle(idToken: String) async throws
    func refreshSession() async throws
    func signOut()
}
