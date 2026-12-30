struct BriefSignalSummaryUiModel: Equatable {
    let summary: String
    let filters: [BriefSignalSummaryFilter]
    var selectedFilterType: MomensSignalFilterType
    var items: [BriefSignalItemUiModel]
    var nextCursor: String?
    var isExpanded: Bool

    var totalCount: Int {
        filters.first { $0.type == .all }?.count ?? 0
    }

    var hasMore: Bool {
        nextCursor != nil || items.count > Self.defaultVisibleCount
    }

    var hasNextPage: Bool {
        nextCursor != nil
    }

    private static let defaultVisibleCount = 3
}
