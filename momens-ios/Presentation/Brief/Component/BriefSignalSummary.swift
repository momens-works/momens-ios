import SwiftUI

struct BriefSignalSummary: View {
    let count: Int
    let content: String

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            MomensSectionTitle("시그널 요약", style: .bold, detail: "\(count)")

            Text(count == 0 ? "시그널 요약이 존재하지 않습니다" : content)
                .foregroundStyle(MomensColor.gray700)
                .momensFont(.bodyM12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
                .background(MomensColor.white, in: .rect(cornerRadius: 8))
        }
    }
}

#Preview("BriefSignalSummary") {
    BriefSignalSummary(
        count: BriefUiState.sample.signalCount,
        content: BriefUiState.sample.signalSummary
    )
        .padding(16)
        .background(MomensColor.uiBackground)
}

#Preview("BriefSignalSummary - Empty") {
    BriefSignalSummary(count: 0, content: "")
        .padding(16)
        .background(MomensColor.uiBackground)
}
