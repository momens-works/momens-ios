import SwiftUI

struct BriefScreen: View {
    let uiState: BriefUiState
    let onProfileTap: () -> Void
    let onFilterTap: (MomensSignalFilterType) -> Void
    let onSummaryExpandedChange: (Bool) -> Void
    let onSummaryLoadMore: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            MomensDefaultHeader(onProfileClick: onProfileTap, backgroundColor: MomensColor.uiBackground)

            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("오늘의 브리프")
                            .foregroundStyle(MomensColor.black)
                            .momensFont(.titleB20)

                        BriefSummaryCard(
                            title: uiState.project.name,
                            targetDate: uiState.project.targetDate,
                            progress: uiState.project.progress,
                            summary: uiState.project.summary
                        )
                    }

                    VStack(alignment: .leading, spacing: 16) {
                        BriefSignalSummary(
                            count: uiState.signalSummary.totalCount,
                            summary: uiState.signalSummary.summary
                        )

                        BriefSignalFilterSummary(
                            selectedFilterType: uiState.signalSummary.selectedFilterType,
                            filters: uiState.signalSummary.filters,
                            summaries: uiState.signalSummary.items,
                            hasMoreSummaries: uiState.signalSummary.hasMore,
                            canLoadMoreSummaries: uiState.signalSummary.hasNextPage,
                            isSummaryExpanded: uiState.signalSummary.isExpanded,
                            onFilterTap: onFilterTap,
                            onSummaryExpandedChange: onSummaryExpandedChange,
                            onSummaryLoadMore: onSummaryLoadMore
                        )
                    }

                    BriefCurrentPriority(priorities: uiState.priorities)
                }
                .padding(.horizontal, 16)
                .padding(.top, 12)
                .padding(.bottom, 45)
            }
        }
        .background(MomensColor.uiBackground)
    }
}

#Preview("BriefScreen") {
    BriefScreen(
        uiState: .fake,
        onProfileTap: {},
        onFilterTap: { _ in },
        onSummaryExpandedChange: { _ in },
        onSummaryLoadMore: {}
    )
}
