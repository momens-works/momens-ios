import Alamofire
import Foundation

nonisolated protocol EndPoint {
    var path: String { get }
    var method: HTTPMethod { get }
    var queryItems: [URLQueryItem] { get }
    var body: (any Encodable)? { get }
    var requiresAuth: Bool { get }
}

nonisolated extension EndPoint {
    var queryItems: [URLQueryItem] { [] }
    var body: (any Encodable)? { nil }
    var requiresAuth: Bool { true }
}
