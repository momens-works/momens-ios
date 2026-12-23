import Foundation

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
