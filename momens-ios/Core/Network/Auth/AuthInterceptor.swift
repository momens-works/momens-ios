import Alamofire
import Foundation

nonisolated final class AuthInterceptor: RequestInterceptor, @unchecked Sendable {
    private let tokenStore: TokenStore
    private let refresher: any TokenRefreshing

    init(tokenStore: TokenStore, refresher: any TokenRefreshing) {
        self.tokenStore = tokenStore
        self.refresher = refresher
    }

    func adapt(
        _ urlRequest: URLRequest,
        for session: Session,
        completion: @escaping (Result<URLRequest, Error>) -> Void
    ) {
        var request = urlRequest
        if let accessToken = tokenStore.accessToken {
            request.setValue("Bearer \(accessToken.value)", forHTTPHeaderField: "Authorization")
        }
        completion(.success(request))
    }

    func retry(
        _ request: Request,
        for session: Session,
        dueTo error: Error,
        completion: @escaping (RetryResult) -> Void
    ) {
        guard request.response?.statusCode == 401, request.retryCount == 0 else {
            completion(.doNotRetry)
            return
        }

        let usedAuthorization = request.request?.value(forHTTPHeaderField: "Authorization")
        if let currentToken = tokenStore.accessToken, usedAuthorization != "Bearer \(currentToken.value)" {
            completion(.retry)
            return
        }

        Task {
            let isRefreshed = await refresher.refresh()
            completion(isRefreshed && !request.isCancelled ? .retry : .doNotRetry)
        }
    }
}
