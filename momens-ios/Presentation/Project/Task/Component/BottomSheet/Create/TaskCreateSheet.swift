import SwiftUI

struct TaskCreateSheet: View {
    let uiModel: TaskCreateUiModel
    let onTitleChange: (String) -> Void
    let onRoleTap: (TaskRole) -> Void
    let onPriorityTap: (MomensImportantStatusLevel) -> Void
    let onDueDateTap: () -> Void
    let onReset: () -> Void
    let onCreate: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 32) {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    TaskBottomSheetHeader(title: "새 태스크 생성")

                    VStack(alignment: .leading, spacing: 16) {
                         VStack(alignment: .leading, spacing: 4) {
                            Text("제목")
                                .momensFont(.bodyB14)
                                .foregroundStyle(MomensColor.gray700)
                            MomensCountInput(
                                text: Binding(get: { uiModel.title }, set: onTitleChange),
                                placeholder: "Title",
                                maximumCount: TaskCreateUiModel.maximumTitleCount
                            )
                        }
                        VStack(alignment: .leading, spacing: 8) {
                            Text("역할")
                                .momensFont(.bodyB14)
                                .foregroundStyle(MomensColor.gray700)
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 8) {
                                    ForEach(TaskRole.allCases, id: \.self) { role in
                                        MomensButton(
                                            text: role.title,
                                            action: { onRoleTap(role) },
                                            isSelected: uiModel.roles.contains(role)
                                        )
                                    }
                                }
                            }
                        }
                        VStack(alignment: .leading, spacing: 8) {
                            Text("우선순위")
                                .momensFont(.bodyB14)
                                .foregroundStyle(MomensColor.gray700)
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 8) {
                                    ForEach(MomensImportantStatusLevel.allCases, id: \.self) { level in
                                        priorityButton(level)
                                    }
                                }
                            }
                        }
                        VStack(alignment: .leading, spacing: 4) {
                            Text("마감일")
                                .momensFont(.bodyB14)
                                .foregroundStyle(MomensColor.gray700)
                            Button(action: onDueDateTap) {
                                Text(uiModel.dueDate.displayText)
                                    .momensFont(.bodyM14)
                                    .foregroundStyle(
                                        uiModel.dueDate == .notSelected ? MomensColor.gray300 : MomensColor.gray800
                                    )
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(.vertical, 6)
                                    .contentShape(.rect)
                            }
                            .buttonStyle(MomensNoEffectButtonStyle())
                            .overlay(alignment: .bottom) {
                                MomensColor.gray300.frame(height: 1)
                            }
                        }
                    }
                }
            }
            .scrollBounceBehavior(.basedOnSize)
            .scrollDismissesKeyboard(.interactively)

            TaskBottomSheetActions(
                applyTitle: "생성하기",
                isApplyEnabled: uiModel.canCreate,
                onReset: onReset,
                onApply: onCreate
            )
            .padding(.horizontal, 4)
        }
    }

    private func priorityButton(_ level: MomensImportantStatusLevel) -> some View {
        let isSelected = uiModel.priority == level
        return Button {
            onPriorityTap(level)
        } label: {
            MomensImportantStatus(level: level, style: isSelected ? .selected : .unselected)
        }
        .buttonStyle(MomensNoEffectButtonStyle())
    }
}

#Preview("TaskCreateSheet") {
    TaskCreateSheet(
        uiModel: .init(),
        onTitleChange: { _ in },
        onRoleTap: { _ in },
        onPriorityTap: { _ in },
        onDueDateTap: {},
        onReset: {},
        onCreate: {}
    )
    .padding(16)
}
