import Alamofire
import Foundation

actor TokenRefresher {
    private let baseURL: String
    private let tokenStore: TokenStore
    private let session: Session
    private var refreshTask: Task<Bool, Never>?

    init(baseURL: String, tokenStore: TokenStore, session: Session) {
        self.baseURL = baseURL
        self.tokenStore = tokenStore
        self.session = session
    }

    func refresh() async -> Bool {
        if let refreshTask {
            return await refreshTask.value
        }

        let task = Task { await performRefresh() }
        refreshTask = task
        let isRefreshed = await task.value
        refreshTask = nil
        return isRefreshed
    }

    private func performRefresh() async -> Bool {
        guard let refreshToken = tokenStore.refreshToken, !refreshToken.isEmpty else {
            tokenStore.clear()
            return false
        }

        let response = await session
            .request(
                "\(baseURL)/api/auth/refresh",
                method: .post,
                parameters: TokenRefreshRequest(refreshToken: refreshToken),
                encoder: JSONParameterEncoder(encoder: JSONEncoder.momens)
            )
            .validate()
            .serializingDecodable(TokenRefreshResponse.self, decoder: JSONDecoder.momens)
            .response

        switch response.result {
        case .success(let tokens):
            tokenStore.save(accessToken: tokens.accessToken, refreshToken: tokens.refreshToken)
            return true
        case .failure:
            if response.response?.statusCode == 401 {
                tokenStore.clear()
            }
            return false
        }
    }
}
