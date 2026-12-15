nonisolated protocol TokenRefreshing: Sendable {
    func refresh() async -> Bool
}
