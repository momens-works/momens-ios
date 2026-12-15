import Alamofire

nonisolated protocol EndPoint {
    var path: String { get }
    var method: HTTPMethod { get }
    var body: (any Encodable)? { get }
    var requiresAuth: Bool { get }
}

extension EndPoint {
    var body: (any Encodable)? { nil }
    var requiresAuth: Bool { true }
}
