import Alamofire
import Foundation
import OSLog

nonisolated final class APIClient: Sendable {
    private static let logger = Logger(subsystem: Bundle.main.bundleIdentifier ?? "momens-ios", category: "Network")

    private static let apiVersion = "1"

    private let baseURL: String
    private let session: Session
    private let authInterceptor: AuthInterceptor

    init(
        baseURL: String,
        tokenStore: TokenStore,
        refresher: any TokenRefreshing,
        session: Session = APIClient.makeSession()
    ) {
        self.baseURL = baseURL
        self.session = session
        self.authInterceptor = AuthInterceptor(tokenStore: tokenStore, refresher: refresher)
    }

    static func makeSession() -> Session {
        let configuration = URLSessionConfiguration.default
        configuration.timeoutIntervalForRequest = AppConfig.requestTimeout
        return Session(configuration: configuration)
    }

    func request<T: Decodable>(_ endPoint: EndPoint, as type: T.Type = T.self) async throws -> T {
        let urlRequest = try makeURLRequest(endPoint)
        let response = await session
            .request(urlRequest, interceptor: endPoint.requiresAuth ? authInterceptor : nil)
            .validate()
            .serializingDecodable(T.self, decoder: JSONDecoder.momens)
            .response

        switch response.result {
        case .success(let value):
            return value
        case .failure(let error):
            let statusCode = response.response?.statusCode
            let serverError = Self.decodeServerError(from: response.data)
            #if DEBUG
            let request = "\(endPoint.method.rawValue) \(endPoint.path)"
            let code = serverError?.code ?? "-"
            let message = serverError?.message ?? "-"
            Self.logger.debug(
                """
                \(request, privacy: .public) failed: status=\(statusCode ?? -1) \
                code=\(code, privacy: .public) message=\(message, privacy: .public)
                """
            )
            #endif
            throw Self.mapError(error, statusCode: statusCode, serverError: serverError)
        }
    }

    private func makeURLRequest(_ endPoint: EndPoint) throws -> URLRequest {
        guard var components = URLComponents(string: baseURL + endPoint.path) else {
            throw APIError.invalidURL
        }
        if !endPoint.queryItems.isEmpty {
            components.queryItems = endPoint.queryItems
        }
        guard let url = components.url else {
            throw APIError.invalidURL
        }

        var urlRequest = URLRequest(url: url)
        urlRequest.method = endPoint.method
        urlRequest.setValue(Self.apiVersion, forHTTPHeaderField: "API-Version")

        if let body = endPoint.body {
            urlRequest.httpBody = try JSONEncoder.momens.encode(body)
            urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        }
        return urlRequest
    }

    private static func decodeServerError(from data: Data?) -> ServerErrorBody? {
        guard let data else { return nil }
        return try? JSONDecoder.momens.decode(ServerErrorEnvelope.self, from: data).error
    }

    private static func mapError(_ error: AFError, statusCode: Int?, serverError: ServerErrorBody?) -> APIError {
        if statusCode == 401 {
            return .unauthorized(serverError)
        }
        if let statusCode, !(200..<300).contains(statusCode) {
            return .server(statusCode: statusCode, error: serverError)
        }
        if error.isResponseSerializationError {
            return .decoding(error)
        }
        return .network(error)
    }
}
