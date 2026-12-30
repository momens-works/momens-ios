import SwiftUI

struct BriefScreen: View {
    let uiState: BriefUiState
    let onProfileTap: () -> Void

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

                    BriefSignalSummary(count: uiState.signalSummary.totalCount, summary: uiState.signalSummary.summary)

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
    BriefScreen(uiState: .fake, onProfileTap: {})
}
