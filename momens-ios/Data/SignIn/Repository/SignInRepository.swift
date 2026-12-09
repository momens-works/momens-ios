protocol SignInRepository {
    func signInWithGoogle(idToken: String) async throws
    func signOut()
}
