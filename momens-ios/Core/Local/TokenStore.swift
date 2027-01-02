nonisolated enum TokenStoreError: Error, Equatable {
    case saveFailed(status: Int32)
}

nonisolated protocol TokenStore: Sendable {
    var accessToken: AccessToken? { get }
    var refreshToken: RefreshToken? { get }

    func save(accessToken: AccessToken, refreshToken: RefreshToken) throws
    func clear()
}
