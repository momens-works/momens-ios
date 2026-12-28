struct SignalCardUiModel: Identifiable, Equatable {
    let id: String
    let type: MomensSignalTagType
    let title: String
    let impact: String
    let sources: [MomensSourceType]
    let evidenceCount: Int
    let relativeTime: String
}
