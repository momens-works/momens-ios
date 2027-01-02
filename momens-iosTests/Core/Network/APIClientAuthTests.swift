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
        let tokenStore = FakeTokenStore(accessToken: AccessToken("old"), refreshToken: RefreshToken("r1"))
        StubURLProtocol.setHandler { request in
            switch request.value(forHTTPHeaderField: "Authorization") {
            case "Bearer new":
                return (200, #"{"value":"ok"}"#)
            default:
                return (401, "{}")
            }
        }

        let refresher = FakeTokenRefresher {
            try? tokenStore.save(accessToken: AccessToken("new"), refreshToken: RefreshToken("r2"))
            return true
        }
        let client = makeClient(tokenStore: tokenStore, refresher: refresher)

        let response: PingResponse = try await client.request(TestAPI.ping)

        XCTAssertEqual(response.value, "ok")
        XCTAssertEqual(tokenStore.accessToken, AccessToken("new"))
        XCTAssertEqual(tokenStore.refreshToken, RefreshToken("r2"))
        XCTAssertEqual(refresher.callCount, 1)
        XCTAssertEqual(StubURLProtocol.paths, ["/api/ping", "/api/ping"])
    }

    func testRefreshFailureClearsTokensAndThrowsUnauthorized() async {
        let tokenStore = FakeTokenStore(accessToken: AccessToken("old"), refreshToken: RefreshToken("r1"))
        StubURLProtocol.setHandler { _ in (401, "{}") }
        let refresher = FakeTokenRefresher {
            tokenStore.clear()
            return false
        }
        let client = makeClient(tokenStore: tokenStore, refresher: refresher)

        do {
            let _: PingResponse = try await client.request(TestAPI.ping)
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
        let tokenStore = FakeTokenStore(accessToken: AccessToken("old"), refreshToken: RefreshToken("r1"))
        StubURLProtocol.setHandler { request in
            let hasAuth = request.value(forHTTPHeaderField: "Authorization") != nil
            return (200, hasAuth ? #"{"value":"auth"}"# : #"{"value":"none"}"#)
        }

        let response: PingResponse = try await makeClient(tokenStore: tokenStore).request(TestAPI.open)

        XCTAssertEqual(response.value, "none")
    }

    func testQueryItemsAreAppendedToURL() async throws {
        let tokenStore = FakeTokenStore(accessToken: AccessToken("old"), refreshToken: RefreshToken("r1"))
        let recorder = QueryRecorder()
        StubURLProtocol.setHandler { request in
            recorder.query = request.url?.query
            return (200, #"{"value":"ok"}"#)
        }

        let _: PingResponse = try await makeClient(tokenStore: tokenStore).request(TestAPI.search)

        XCTAssertEqual(recorder.query, "cursor=abc&filter=risk")
        XCTAssertEqual(StubURLProtocol.paths, ["/api/ping"])
    }

    func testRequestIncludesAPIVersionHeader() async throws {
        let tokenStore = FakeTokenStore(accessToken: AccessToken("old"), refreshToken: RefreshToken("r1"))
        StubURLProtocol.setHandler { request in
            (200, request.value(forHTTPHeaderField: "API-Version") == "1" ? #"{"value":"1"}"# : #"{"value":"none"}"#)
        }

        let response: PingResponse = try await makeClient(tokenStore: tokenStore).request(TestAPI.open)

        XCTAssertEqual(response.value, "1")
    }

    private func makeClient(
        tokenStore: TokenStore,
        refresher: any TokenRefreshing = FakeTokenRefresher { false }
    ) -> APIClient {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [StubURLProtocol.self]
        return APIClient(
            baseURL: "https://stub.momens.test",
            tokenStore: tokenStore,
            refresher: refresher,
            session: Session(configuration: configuration)
        )
    }
}

private nonisolated final class FakeTokenRefresher: TokenRefreshing, @unchecked Sendable {
    private let lock = NSLock()
    private var calls = 0
    private let action: @Sendable () -> Bool

    init(action: @escaping @Sendable () -> Bool) {
        self.action = action
    }

    var callCount: Int { lock.withLock { calls } }

    func refresh() async -> Bool {
        lock.withLock { calls += 1 }
        return action()
    }
}

private nonisolated final class QueryRecorder: @unchecked Sendable {
    private let lock = NSLock()
    private var stored: String?

    var query: String? {
        get { lock.withLock { stored } }
        set { lock.withLock { stored = newValue } }
    }
}

private nonisolated struct PingResponse: Decodable {
    let value: String
}

private nonisolated enum TestAPI: EndPoint {
    case ping
    case open
    case search

    var path: String { "/api/ping" }
    var method: HTTPMethod { .get }
    var queryItems: [URLQueryItem] {
        switch self {
        case .search: [URLQueryItem(name: "cursor", value: "abc"), URLQueryItem(name: "filter", value: "risk")]
        case .ping, .open: []
        }
    }
    var requiresAuth: Bool {
        switch self {
        case .ping, .search: true
        case .open: false
        }
    }
}
