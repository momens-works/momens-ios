import SwiftUI

struct TaskDetailPurposeSection: View {
    let purpose: String?

    private var hasPurpose: Bool {
        !(purpose?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            MomensSectionTitle("목적", style: .bold)

            Text(hasPurpose ? (purpose ?? "") : "목적이 입력되지 않았습니다.")
                .momensFont(.bodyM12)
                .foregroundStyle(hasPurpose ? MomensColor.gray800 : MomensColor.gray300)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

#Preview("Purpose - Long Text and Empty") {
    VStack(alignment: .leading, spacing: 18) {
        TaskDetailPurposeSection(purpose: String(repeating: "프로젝트의 목표와 기대 효과를 공유합니다. ", count: 8))
        TaskDetailPurposeSection(purpose: nil)
    }
    .padding(20)
}
