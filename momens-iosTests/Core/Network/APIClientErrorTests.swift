import Alamofire
import Foundation
@testable import momens_ios
import XCTest

final class APIClientErrorTests: XCTestCase {
    private let googleTokenInvalid = ServerErrorBody(
        code: "AUTH_GOOGLE_TOKEN_INVALID",
        message: "Google ID 토큰이 유효하지 않습니다."
    )

    override func tearDown() {
        StubURLProtocol.reset()
        super.tearDown()
    }

    func testUnauthorizedResponseCarriesServerError() async {
        StubURLProtocol.setHandler { _ in
            (401, #"{"error":{"code":"AUTH_GOOGLE_TOKEN_INVALID","message":"Google ID 토큰이 유효하지 않습니다."}}"#)
        }

        let error = await requestError()

        guard case .unauthorized(let serverError) = error else {
            return XCTFail("expected unauthorized, got \(String(describing: error))")
        }
        XCTAssertEqual(serverError, googleTokenInvalid)
    }

    func testServerErrorResponseCarriesStatusCodeAndServerError() async {
        StubURLProtocol.setHandler { _ in
            (500, #"{"error":{"code":"INTERNAL","message":"서버 오류"}}"#)
        }

        let error = await requestError()

        guard case .server(let statusCode, let serverError) = error else {
            return XCTFail("expected server, got \(String(describing: error))")
        }
        XCTAssertEqual(statusCode, 500)
        XCTAssertEqual(serverError, ServerErrorBody(code: "INTERNAL", message: "서버 오류"))
    }

    func testUnauthorizedResponseWithUnparsableBodyHasNoServerError() async {
        StubURLProtocol.setHandler { _ in (401, "not json") }

        let error = await requestError()

        guard case .unauthorized(let serverError) = error else {
            return XCTFail("expected unauthorized, got \(String(describing: error))")
        }
        XCTAssertNil(serverError)
    }

    func testServerErrorResponseWithEmptyObjectBodyHasNoServerError() async {
        StubURLProtocol.setHandler { _ in (503, "{}") }

        let error = await requestError()

        guard case .server(let statusCode, let serverError) = error else {
            return XCTFail("expected server, got \(String(describing: error))")
        }
        XCTAssertEqual(statusCode, 503)
        XCTAssertNil(serverError)
    }

    func testSuccessStatusWithUnparsableBodyIsDecodingError() async {
        StubURLProtocol.setHandler { _ in (200, "not json") }

        let error = await requestError()

        guard case .decoding = error else {
            return XCTFail("expected decoding, got \(String(describing: error))")
        }
    }

    private func requestError() async -> APIError? {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [StubURLProtocol.self]
        let client = APIClient(
            baseURL: "https://stub.momens.test",
            tokenStore: FakeTokenStore(),
            refresher: TokenRefresher { false },
            session: Session(configuration: configuration)
        )

        do {
            let _: ErrorTestResponse = try await client.request(ErrorTestAPI.open)
            XCTFail("expected error")
            return nil
        } catch {
            return error as? APIError
        }
    }
}

private nonisolated struct ErrorTestResponse: Decodable {
    let value: String
}

private nonisolated enum ErrorTestAPI: EndPoint {
    case open

    var path: String { "/api/error-test" }
    var method: HTTPMethod { .get }
    var requiresAuth: Bool { false }
}
