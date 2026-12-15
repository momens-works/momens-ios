import Alamofire

nonisolated enum SignInAPI: EndPoint {
    case googleToken(SignInTokenRequest)
    case refresh(TokenRefreshRequest)

    var path: String {
        switch self {
        case .googleToken:
            "/api/auth/google/token"
        case .refresh:
            "/api/auth/refresh"
        }
    }

    var method: HTTPMethod {
        switch self {
        case .googleToken, .refresh:
            .post
        }
    }

    var body: (any Encodable)? {
        switch self {
        case .googleToken(let request):
            request
        case .refresh(let request):
            request
        }
    }

    var requiresAuth: Bool {
        switch self {
        case .googleToken, .refresh:
            false
        }
    }
}
