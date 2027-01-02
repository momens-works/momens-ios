nonisolated struct TokenResponse: Decodable {
    let accessToken: AccessToken
    let refreshToken: RefreshToken
    let tokenType: String
    let expiresIn: Int
}
