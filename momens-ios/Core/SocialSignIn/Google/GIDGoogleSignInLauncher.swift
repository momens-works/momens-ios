import GoogleSignIn
import UIKit

struct GIDGoogleSignInLauncher: GoogleSignInLauncher {
    func launch() async throws -> String {
        guard let configuration = Self.makeConfiguration() else {
            throw GoogleSignInError.missingConfiguration
        }
        guard let presentingViewController = UIApplication.shared.topViewController else {
            throw GoogleSignInError.missingPresentingViewController
        }

        GIDSignIn.sharedInstance.configuration = configuration

        do {
            let result = try await GIDSignIn.sharedInstance.signIn(withPresenting: presentingViewController)
            guard let idToken = result.user.idToken?.tokenString else {
                throw SocialSignInError.missingCredential
            }
            return idToken
        } catch let error as GoogleSignInError {
            throw error
        } catch let error as SocialSignInError {
            throw error
        } catch {
            throw Self.mapError(error)
        }
    }

    func clearCredentialState() {
        GIDSignIn.sharedInstance.signOut()
    }

    private static func makeConfiguration() -> GIDConfiguration? {
        guard
            let clientID = infoValue(for: "GIDClientID"),
            let serverClientID = infoValue(for: "GIDServerClientID")
        else {
            return nil
        }
        return GIDConfiguration(clientID: clientID, serverClientID: serverClientID)
    }

    private static func infoValue(for key: String) -> String? {
        guard let value = Bundle.main.object(forInfoDictionaryKey: key) as? String, !value.isEmpty else {
            return nil
        }
        return value
    }

    private static func mapError(_ error: Error) -> SocialSignInError {
        if let signInError = error as? GIDSignInError, signInError.code == .canceled {
            return .cancelled
        }
        return .failed(error)
    }
}

private extension UIApplication {
    var topViewController: UIViewController? {
        let rootViewController = connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap(\.windows)
            .first(where: \.isKeyWindow)?
            .rootViewController

        var current = rootViewController
        while let presented = current?.presentedViewController {
            current = presented
        }
        return current
    }
}
