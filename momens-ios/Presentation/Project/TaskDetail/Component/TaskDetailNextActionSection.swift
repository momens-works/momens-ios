import SwiftUI

struct TaskDetailNextActionSection: View {
    let recommendationText: String?

    private var displayText: String {
        guard let recommendationText,
              !recommendationText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return "목적과 완료 기준을 입력하면, 민수가 다음 행동을 제안해드려요"
        }
        return recommendationText
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            MomensSectionTitle("다음행동", style: .bold)
            MomensTextBox(text: displayText, tintColor: MomensColor.primary50)
        }
    }
}

#Preview("Next Action - Default and Empty") {
    VStack(alignment: .leading, spacing: 18) {
        TaskDetailNextActionSection(recommendationText: "민수가 추천해주는 다음행동이에요")
        TaskDetailNextActionSection(recommendationText: nil)
    }
    .padding(20)
}
