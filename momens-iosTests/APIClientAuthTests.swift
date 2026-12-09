import Alamofire
import Foundation
@testable import momens_ios
import XCTest

final class APIClientAuthTests: XCTestCase {
    override func tearDown() {
        StubURLProtocol.reset()
        super.tearDown()
    }

    func testUnauthorizedRefreshesTokenAndRetries() async throws {
        let tokenStore = FakeTokenStore(accessToken: "old", refreshToken: "r1")
        StubURLProtocol.setHandler { request in
            switch (request.url?.path, request.value(forHTTPHeaderField: "Authorization")) {
            case ("/api/auth/refresh", _):
                return (200, #"{"access_token":"new","refresh_token":"r2","token_type":"Bearer","expires_in":3600}"#)
            case ("/api/ping", "Bearer new"):
                return (200, #"{"value":"ok"}"#)
            default:
                return (401, "{}")
            }
        }

        let response: PingResponse = try await makeClient(tokenStore: tokenStore).request(TestAPI.ping)

        XCTAssertEqual(response.value, "ok")
        XCTAssertEqual(tokenStore.accessToken, "new")
        XCTAssertEqual(tokenStore.refreshToken, "r2")
        XCTAssertEqual(StubURLProtocol.paths, ["/api/ping", "/api/auth/refresh", "/api/ping"])
    }

    func testRefreshFailureClearsTokensAndThrowsUnauthorized() async {
        let tokenStore = FakeTokenStore(accessToken: "old", refreshToken: "r1")
        StubURLProtocol.setHandler { _ in (401, "{}") }

        do {
            let _: PingResponse = try await makeClient(tokenStore: tokenStore).request(TestAPI.ping)
            XCTFail("expected error")
        } catch let error as APIError {
            guard case .unauthorized = error else { return XCTFail("expected unauthorized") }
            XCTAssertNil(tokenStore.accessToken)
            XCTAssertNil(tokenStore.refreshToken)
        } catch {
            XCTFail("unexpected error \(error)")
        }
    }

    func testEndPointWithoutAuthSendsNoAuthorizationHeader() async throws {
        let tokenStore = FakeTokenStore(accessToken: "old", refreshToken: "r1")
        StubURLProtocol.setHandler { request in
            let hasAuth = request.value(forHTTPHeaderField: "Authorization") != nil
            return (200, hasAuth ? #"{"value":"auth"}"# : #"{"value":"none"}"#)
        }

        let response: PingResponse = try await makeClient(tokenStore: tokenStore).request(TestAPI.open)

        XCTAssertEqual(response.value, "none")
    }

    private func makeClient(tokenStore: TokenStore) -> APIClient {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [StubURLProtocol.self]
        return APIClient(
            baseURL: "https://stub.momens.test",
            tokenStore: tokenStore,
            session: Session(configuration: configuration)
        )
    }
}

private nonisolated struct PingResponse: Decodable {
    let value: String
}

private nonisolated enum TestAPI: EndPoint {
    case ping
    case open

    var path: String { "/api/ping" }
    var method: HTTPMethod { .get }
    var requiresAuth: Bool {
        switch self {
        case .ping: true
        case .open: false
        }
    }
}

nonisolated final class StubURLProtocol: URLProtocol, @unchecked Sendable {
    private static let lock = NSLock()
    private nonisolated(unsafe) static var handler: ((URLRequest) -> (Int, String))?
    private nonisolated(unsafe) static var recordedPaths: [String] = []

    static var paths: [String] { lock.withLock { recordedPaths } }

    static func setHandler(_ handler: @escaping (URLRequest) -> (Int, String)) {
        lock.withLock {
            self.handler = handler
            recordedPaths = []
        }
    }

    static func reset() {
        lock.withLock {
            handler = nil
            recordedPaths = []
        }
    }

    override static func canInit(with request: URLRequest) -> Bool { true }
    override static func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        let handler = Self.lock.withLock { () -> ((URLRequest) -> (Int, String))? in
            Self.recordedPaths.append(request.url?.path ?? "")
            return Self.handler
        }
        let (statusCode, body) = handler?(request) ?? (500, "{}")
        let response = HTTPURLResponse(
            url: request.url ?? URL(fileURLWithPath: "/"),
            statusCode: statusCode,
            httpVersion: nil,
            headerFields: ["Content-Type": "application/json"]
        )
        if let response {
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        }
        client?.urlProtocol(self, didLoad: Data(body.utf8))
        client?.urlProtocolDidFinishLoading(self)
    }

    override func stopLoading() {}
}
