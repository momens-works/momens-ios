import SwiftUI

struct BriefSummaryCard: View {
    let title: String
    let targetDate: String?
    let progress: Double
    let summary: String?

    private var progressPercent: Int {
        Int((min(max(progress, 0), 1) * 100).rounded())
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .foregroundStyle(MomensColor.white)
                .momensFont(.bodyB16)

            VStack(spacing: 4) {
                HStack {
                    summaryLabel(
                        "목표",
                        value: targetDate ?? "-",
                        labelColor: MomensColor.gray100,
                        valueColor: MomensColor.primary10
                    )

                    Spacer()

                    summaryLabel(
                        "진행률",
                        value: "\(progressPercent)%",
                        labelColor: MomensColor.white,
                        valueColor: MomensColor.white
                    )
                }

                BriefProgressBar(progress: progress)
            }

            MomensTextBox(text: summary ?? "목적이 입력되지 않았습니다", iconAssetName: nil)
        }
        .padding(.horizontal, 16)
        .padding(.top, 16)
        .padding(.bottom, 20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(MomensColor.primary100, in: .rect(cornerRadius: 8))
    }

    private func summaryLabel(_ title: String, value: String, labelColor: Color, valueColor: Color) -> some View {
        HStack(spacing: 2) {
            Text(title)
                .foregroundStyle(labelColor)
                .momensFont(.captionM10)

            Text(value)
                .foregroundStyle(valueColor)
                .momensFont(.captionB10)
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview("BriefSummaryCard") {
    VStack(spacing: 16) {
        BriefSummaryCard(
            title: "Q2 Activation Readiness",
            targetDate: "6월 30일",
            progress: 0.64,
            summary: "목표일까지 Q2 Activation Readiness 범위의 회원 가입 MVP를 안정적으로 릴리즈한다."
        )

        BriefSummaryCard(title: "Q2 Activation Readiness", targetDate: nil, progress: 0, summary: nil)
    }
    .padding(16)
    .background(MomensColor.uiBackground)
}
