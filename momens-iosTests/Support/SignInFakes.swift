import Foundation
@testable import momens_ios

struct FakeGoogleSignInLauncher: GoogleSignInLauncher {
    let result: Result<String, Error>

    func launch() async throws -> String {
        try result.get()
    }

    func clearCredentialState() {}
}

final class FakeSignInRepository: SignInRepository {
    private(set) var receivedIdTokens: [String] = []
    private let error: Error?
    private let refreshError: Error?

    init(error: Error? = nil, refreshError: Error? = nil) {
        self.error = error
        self.refreshError = refreshError
    }

    func signInWithGoogle(idToken: String) async throws {
        receivedIdTokens.append(idToken)
        if let error { throw error }
    }

    func refreshSession() async throws {
        if let refreshError { throw refreshError }
    }

    func signOut() {}
}

struct FakeOnboardingStore: OnboardingStore {
    let hasSeen: Bool

    func hasSeenOnboarding() -> Bool { hasSeen }
    func saveHasSeenOnboarding(_ hasSeen: Bool) {}
}

nonisolated final class FakeTokenStore: TokenStore, @unchecked Sendable {
    private let lock = NSLock()
    private var access: String?
    private var refresh: String?

    init(accessToken: String? = nil, refreshToken: String? = nil) {
        access = accessToken
        refresh = refreshToken
    }

    var accessToken: String? { lock.withLock { access } }
    var refreshToken: String? { lock.withLock { refresh } }

    func save(accessToken: String, refreshToken: String) {
        lock.withLock {
            access = accessToken
            refresh = refreshToken
        }
    }

    func clear() {
        lock.withLock {
            access = nil
            refresh = nil
        }
    }
}
