struct BriefPriorityUiModel: Identifiable, Equatable {
    let rank: Int
    let title: String
    let taskId: String

    var id: String { taskId }
}
