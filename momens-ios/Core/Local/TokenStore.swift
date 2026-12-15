nonisolated protocol TokenStore: Sendable {
    var accessToken: AccessToken? { get }
    var refreshToken: RefreshToken? { get }

    func save(accessToken: AccessToken, refreshToken: RefreshToken)
    func clear()
}
