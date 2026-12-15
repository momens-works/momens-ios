enum MomensSignalSortType: Hashable {
    case minsuUrgency
    case newestFirst
    case oldestFirst

    var title: String {
        switch self {
        case .minsuUrgency: "민수 시급도순"
        case .newestFirst: "최신순"
        case .oldestFirst: "오래된 순"
        }
    }
}
