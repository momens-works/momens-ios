protocol GoogleSignInLauncher {
    func launch() async throws -> String
    func clearCredentialState()
}
