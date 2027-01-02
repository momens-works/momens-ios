import SwiftUI

struct TaskDetailCompletionSection: View {
    let items: [TaskDetailChecklistUiModel]
    var mutatingItemIds: Set<String> = []
    let onCheckedChange: (String, Bool) -> Void

    private var completedCount: Int { items.filter(\.isCompleted).count }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            MomensSectionTitle("완료", style: .bold, detail: "\(completedCount)/\(items.count)")

            VStack(alignment: .leading, spacing: 10) {
                ForEach(items) { item in
                    MomensCheckBox(
                        isChecked: item.isCompleted,
                        label: item.title
                    ) { checked in
                        onCheckedChange(item.id, checked)
                    }
                    .disabled(mutatingItemIds.contains(item.id))
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
            .background(MomensColor.white, in: .rect(cornerRadius: 8))
            .overlay {
                RoundedRectangle(cornerRadius: 8)
                    .strokeBorder(MomensColor.gray100, lineWidth: 1)
            }
            .momensShadow(MomensEffect.uiShadow)
        }
    }
}

#Preview("Completion - Interactive") {
    @Previewable @State var items = [
        TaskDetailChecklistUiModel(id: "1", title: "회원가입 정책 검토", isCompleted: true),
        TaskDetailChecklistUiModel(
            id: "2",
            title: "회원가입 에러 메시지의 긴 완료 기준이 여러 줄에 걸쳐 표시되는지 확인합니다.",
            isCompleted: false
        )
    ]

    TaskDetailCompletionSection(items: items) { id, checked in
        if let index = items.firstIndex(where: { $0.id == id }) {
            items[index].isCompleted = checked
        }
    }
    .padding(20)
}

#Preview("Completion - Empty") {
    TaskDetailCompletionSection(items: [], onCheckedChange: { _, _ in })
        .padding(20)
}
