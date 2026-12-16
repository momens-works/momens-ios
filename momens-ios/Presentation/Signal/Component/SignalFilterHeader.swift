import SwiftUI

struct SignalFilterHeader: View {
    let needsReviewCount: Int
    let reviewedCount: Int

    let selectedTab: SignalReviewTab
    let selectedFilter: MomensSignalFilterType
    let sortType: MomensSignalSortType

    let onTabTap: (SignalReviewTab) -> Void
    let onFilterTap: (MomensSignalFilterType) -> Void
    let onSortTap: () -> Void

    // 브리프랑 순서가 다름 ,, 물어봐야지 ,,
    private let filterOrder: [MomensSignalFilterType] = [.all, .risk, .question, .change, .decision]

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                SignalReviewTabs(
                    selectedTab: selectedTab,
                    needsReviewCount: needsReviewCount,
                    reviewedCount: reviewedCount,
                    onTabTap: onTabTap
                )

                Spacer(minLength: 0)

                SignalSortSelector(sortType: sortType, onSortTap: onSortTap)
            }
            .padding(.horizontal, 16)

            MomensColor.gray200
                .frame(height: 1)

            ScrollView(.horizontal) {
                HStack(spacing: 8) {
                    ForEach(filterOrder, id: \.self) { filter in
                        SignalFilterChipButton(
                            filter: filter,
                            isSelected: selectedFilter == filter,
                            action: { onFilterTap(filter) }
                        )
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }
            .scrollIndicators(.hidden)
        }
        .background(MomensColor.uiBackground)
    }
}

private struct SignalFilterHeaderPreview: View {
    @State private var selectedTab: SignalReviewTab = .needsReview
    @State private var selectedFilter: MomensSignalFilterType = .all

    var body: some View {
        SignalFilterHeader(
            needsReviewCount: 12,
            reviewedCount: 1,
            selectedTab: selectedTab,
            selectedFilter: selectedFilter,
            sortType: .minsuUrgency,
            onTabTap: { selectedTab = $0 },
            onFilterTap: { selectedFilter = $0 },
            onSortTap: {}
        )
    }
}

#Preview("SignalFilterHeader") {
    SignalFilterHeaderPreview()
}
