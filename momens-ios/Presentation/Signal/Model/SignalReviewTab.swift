enum SignalReviewTab: Hashable {
    case needsReview
    case reviewed

    var title: String {
        switch self {
        case .needsReview: "확인 필요"
        case .reviewed: "검토 완료"
        }
    }
}
