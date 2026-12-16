import SwiftUI

struct SignalReviewTabs: View {
    let selectedTab: SignalReviewTab
    let needsReviewCount: Int
    let reviewedCount: Int
    let onTabTap: (SignalReviewTab) -> Void

    var body: some View {
        HStack(spacing: 0) {
            tabButton(.needsReview, count: needsReviewCount)
            tabButton(.reviewed, count: reviewedCount)
        }
    }

    private func tabButton(_ tab: SignalReviewTab, count: Int) -> some View {
        let isSelected = selectedTab == tab

        return Button {
            onTabTap(tab)
        } label: {
            HStack(spacing: 4) {
                Text(tab.title)
                Text("\(count)")
            }
            .momensFont(isSelected ? .bodyB14 : .bodyM14)
            .foregroundStyle(isSelected ? MomensColor.primary100 : MomensColor.gray300)
            .padding(.horizontal, isSelected ? 10 : 16)
            .padding(.vertical, 10)
            .overlay(alignment: .bottom) {
                if isSelected {
                    MomensColor.primary100.frame(height: 2)
                }
            }
        }
        .buttonStyle(MomensNoEffectButtonStyle())
    }
}
