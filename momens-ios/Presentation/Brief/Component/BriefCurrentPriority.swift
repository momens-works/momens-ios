import SwiftUI

struct BriefCurrentPriority: View {
    let priorities: [BriefPriorityUiModel]

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            MomensSectionTitle("현재 우선순위", style: .bold, detail: "\(priorities.count)")

            VStack(alignment: .leading, spacing: 12) {
                ForEach(priorities) { priority in
                    row(priority)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
            .background(MomensColor.white, in: .rect(cornerRadius: 8))
        }
    }

    private func row(_ priority: BriefPriorityUiModel) -> some View {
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

#Preview("BriefCurrentPriority") {
    BriefCurrentPriority(priorities: BriefUiState.sample.priorities)
        .padding(16)
        .background(MomensColor.uiBackground)
}
