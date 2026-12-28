struct BriefSignalSummaryFilter: Identifiable, Equatable {
    let type: MomensSignalFilterType
    let label: String
    let count: Int

    var id: MomensSignalFilterType { type }
}
