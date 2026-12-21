import SwiftUI

struct BriefSignalFilterSummary: View {
    let selectedFilterType: MomensSignalFilterType
    let filters: [BriefSignalSummaryFilter]
    let summaries: [BriefSignalItemUiModel]
    let hasMoreSummaries: Bool
    let canLoadMoreSummaries: Bool
    let isSummaryExpanded: Bool
    let onFilterTap: (MomensSignalFilterType) -> Void
    let onSummaryExpandedChange: (Bool) -> Void
    let onSummaryLoadMore: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            BriefSignalFilterButtonRow(
                selectedFilterType: selectedFilterType,
                filters: filters,
                onFilterTap: onFilterTap
            )

            BriefDropdown(
                items: summaries,
                hasMore: hasMoreSummaries,
                canLoadMore: canLoadMoreSummaries,
                isExpanded: isSummaryExpanded,
                onExpandedChange: onSummaryExpandedChange,
                onLoadMore: onSummaryLoadMore
            )
        }
    }
}

private struct BriefSignalFilterButtonRow: View {
    let selectedFilterType: MomensSignalFilterType
    let filters: [BriefSignalSummaryFilter]
    let onFilterTap: (MomensSignalFilterType) -> Void

    private var visibleFilters: [BriefSignalSummaryFilter] {
        filters.filter { $0.type == .all || $0.count > 0 }
    }

    private var visibleSelectedFilterType: MomensSignalFilterType {
        visibleFilters.contains { $0.type == selectedFilterType } ? selectedFilterType : .all
    }

    var body: some View {
        ScrollView(.horizontal) {
            HStack(spacing: 8) {
                ForEach(visibleFilters) { filter in
                    MomensChipButton(
                        label: filter.label,
                        action: { onFilterTap(filter.type) },
                        count: filter.count,
                        type: filter.type.briefChipButtonType(
                            isSelected: filter.type == visibleSelectedFilterType
                        )
                    )
                }
            }
        }
        .scrollIndicators(.hidden)
        .scrollBounceBehavior(.basedOnSize, axes: .horizontal)
    }
}

private extension MomensSignalFilterType {
    func briefChipButtonType(isSelected: Bool) -> MomensChipButtonType {
        guard isSelected else { return .white }

        switch self {
        case .all:
            return .black
        case .change:
            return .yellow
        case .decision:
            return .purple
        case .question:
            return .mint
        case .risk:
            return .red
        }
    }
}

private struct BriefSignalFilterSummaryPreview: View {
    @State private var selectedFilterType: MomensSignalFilterType = .all
    @State private var isSummaryExpanded = false

    private let filters: [BriefSignalSummaryFilter] = [
        BriefSignalSummaryFilter(type: .all, label: "All", count: 5),
        BriefSignalSummaryFilter(type: .risk, label: "Risk", count: 1),
        BriefSignalSummaryFilter(type: .change, label: "Change", count: 0),
        BriefSignalSummaryFilter(type: .question, label: "Question", count: 1),
        BriefSignalSummaryFilter(type: .decision, label: "Decision", count: 2)
    ]

    private let allSummaries: [BriefSignalItemUiModel] = [
        BriefSignalItemUiModel(id: "1", type: .decision, title: "소셜 로그인은 MVP 범위에서 제외"),
        BriefSignalItemUiModel(id: "2", type: .decision, title: "회원가입 MVP 범위 1차 확정"),
        BriefSignalItemUiModel(id: "3", type: .risk, title: "Android 13+ 권한 요청 플로우 이탈 가능성"),
        BriefSignalItemUiModel(id: "4", type: .question, title: "온보딩 문구 정책 확인 필요"),
        BriefSignalItemUiModel(id: "5", type: .risk, title: "결제 모듈 연동 일정 지연 가능성")
    ]

    private var summaries: [BriefSignalItemUiModel] {
        guard selectedFilterType != .all else { return allSummaries }
        return allSummaries.filter { $0.type.rawValue == selectedFilterType.rawValue }
    }

    var body: some View {
        BriefSignalFilterSummary(
            selectedFilterType: selectedFilterType,
            filters: filters,
            summaries: summaries,
            hasMoreSummaries: false,
            canLoadMoreSummaries: false,
            isSummaryExpanded: isSummaryExpanded,
            onFilterTap: { filterType in
                selectedFilterType = filterType
                isSummaryExpanded = false
            },
            onSummaryExpandedChange: { isSummaryExpanded = $0 },
            onSummaryLoadMore: {}
        )
        .padding(16)
        .background(MomensColor.gray200)
    }
}

#Preview("BriefSignalFilterSummary") {
    BriefSignalFilterSummaryPreview()
}
