actor TokenRefresher: TokenRefreshing {
    private let action: @Sendable () async -> Bool
    private var refreshTask: Task<Bool, Never>?

    init(action: @escaping @Sendable () async -> Bool) {
        self.action = action
    }

    func refresh() async -> Bool {
        if let refreshTask {
            return await refreshTask.value
        }

        let task = Task { await action() }
        refreshTask = task
        let isRefreshed = await task.value
        refreshTask = nil
        return isRefreshed
    }
}
