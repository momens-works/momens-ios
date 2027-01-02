enum UiState<T> {
    case empty
    case loading
    case success(T)
    case failure

    var data: T? {
        if case .success(let data) = self { return data }
        return nil
    }
}

extension UiState: Equatable where T: Equatable {}
