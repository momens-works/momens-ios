import SwiftUI

struct BriefCurrentPriority: View {
    let priorities: [BriefPriorityUiModel]

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            MomensSectionTitle("현재 우선순위", style: .bold, detail: "\(priorities.count)")

            VStack(alignment: .leading, spacing: 12) {
                ForEach(priorities) { priority in
                    priorityRow(priority)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
            .background(MomensColor.white, in: .rect(cornerRadius: 8))
        }
    }

    private func priorityRow(_ priority: BriefPriorityUiModel) -> some View {
        HStack(spacing: 10) {
            Text(String(format: "%02d", priority.rank))
                .foregroundStyle(MomensColor.gray800)
                .momensFont(.bodyB12)

            Text(priority.title)
                .foregroundStyle(MomensColor.gray600)
                .momensFont(.bodyM12)
                .lineLimit(1)
        }
        .accessibilityElement(children: .combine)
    }
}

private let briefPriorityPreviewItems: [BriefPriorityUiModel] = [
    BriefPriorityUiModel(rank: 1, title: "이메일 회원가입 완료율 개선", taskId: "27afd507"),
    BriefPriorityUiModel(rank: 2, title: "Android 13+ 권한 요청 플로우 정비", taskId: "4c8e1f23"),
    BriefPriorityUiModel(rank: 3, title: "온보딩 이탈 구간 계측 추가", taskId: "9d0a2b34"),
    BriefPriorityUiModel(rank: 4, title: "소셜 로그인 제외 범위 QA", taskId: "1e2f3a45")
]

#Preview("BriefCurrentPriority") {
    BriefCurrentPriority(priorities: briefPriorityPreviewItems)
        .padding(16)
        .background(MomensColor.uiBackground)
}
