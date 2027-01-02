import SwiftUI

struct TaskPriorityFilterSheet: View {
    let selectedPriorities: [MomensImportantStatusLevel]
    let onPriorityTap: (MomensImportantStatusLevel) -> Void
    let onReset: () -> Void
    let onApply: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 32) {
            VStack(alignment: .leading, spacing: 20) {
                TaskBottomSheetHeader(title: "우선순위 필터")

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(MomensImportantStatusLevel.allCases, id: \.self) { level in
                            priorityButton(level)
                        }
                    }
                }
            }

            TaskBottomSheetActions(onReset: onReset, onApply: onApply)
            .padding(.horizontal, 4)
        }
    }

    private func priorityButton(_ level: MomensImportantStatusLevel) -> some View {
        let isSelected = selectedPriorities.contains(level)

        return Button {
            onPriorityTap(level)
        } label: {
            MomensImportantStatus(level: level, style: isSelected ? .selected : .unselected)
        }
        .buttonStyle(MomensNoEffectButtonStyle())
    }
}

#Preview("TaskPriorityFilterSheet") {
    TaskPriorityFilterSheet(
        selectedPriorities: [],
        onPriorityTap: { _ in },
        onReset: {},
        onApply: {}
    )
    .padding(16)
}
