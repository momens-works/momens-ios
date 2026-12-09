nonisolated struct TokenRefreshRequest: Encodable {
    let refreshToken: String
}

nonisolated struct TokenRefreshResponse: Decodable {
    let accessToken: String
    let refreshToken: String
}
