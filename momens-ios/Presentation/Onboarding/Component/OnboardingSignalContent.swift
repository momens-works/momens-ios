import SwiftUI

struct OnboardingSignalContent: View {
    let signals: [SignalCardUiModel]

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            MomensDefaultHeader(onProfileClick: {}, backgroundColor: MomensColor.uiBackground)

            VStack(alignment: .leading, spacing: 4) {
                Text("오늘 확인해야 할 시그널")
                    .momensFont(.titleB20)
                    .foregroundStyle(MomensColor.black)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .coachmarkTarget(.signalTitle)

                Text("프로젝트의 의사결정에 영향을 줄 수 있는 변화입니다.")
                    .momensFont(.bodyM14)
                    .foregroundStyle(MomensColor.gray500)
            }
            .padding(.horizontal, 16)

            SignalFilterHeader(
                needsReviewCount: 12,
                reviewedCount: 1,
                selectedTab: .needsReview,
                selectedFilter: .all,
                sortType: .minsuUrgency,
                onTabTap: { _ in },
                onFilterTap: { _ in },
                onSortTap: {}
            )
            .padding(.top, 12)

            VStack(spacing: 10) {
                ForEach(signals) { signal in
                    SignalCard(
                        type: signal.type,
                        title: signal.title,
                        impact: signal.impact,
                        sources: signal.sources,
                        evidenceCount: signal.evidenceCount,
                        relativeTime: signal.relativeTime,
                        onTap: {}
                    )
                    .coachmarkTarget(signal.id == signals.first?.id ? .signalCard : nil)
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)

            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(MomensColor.uiBackground)
        .allowsHitTesting(false)
    }
}

#Preview("OnboardingSignalContent") {
    OnboardingSignalContent(signals: OnboardingUiState.fake.signals)
}
