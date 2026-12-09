import Alamofire

nonisolated enum SignInAPI: EndPoint {
    case googleToken(SignInTokenRequest)

    var path: String {
        switch self {
        case .googleToken:
            "/api/auth/google/token"
        }
    }

    var method: HTTPMethod {
        switch self {
        case .googleToken:
            .post
        }
    }

    var body: (any Encodable)? {
        switch self {
        case .googleToken(let request):
            request
        }
    }

    var requiresAuth: Bool {
        switch self {
        case .googleToken:
            false
        }
    }
}
