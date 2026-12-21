import SwiftUI

struct TaskSection: View {
    let section: TaskSectionUiModel
    let onTaskTap: (String) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            MomensSectionTitle(
                section.type.label,
                detail: section.tasks.count.formatted(),
                iconAsset: section.type.iconAsset
            )

            VStack(spacing: 8) {
                ForEach(section.tasks) { task in
                    TaskListItem(item: task, onTap: onTaskTap)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview("TaskSection - 목록") {
    TaskSection(
        section: TaskSectionUiModel(
            type: .todo,
            tasks: [
                TaskListItemUiModel(
                    id: "task-1",
                    title: "태스크 목록 컴포넌트 구현",
                    roles: ["iOS", "Design"],
                    assignee: "혜민",
                    dueDate: "12/19",
                    isOverdue: true,
                    priority: .medium,
                    attachmentCount: 2
                )
            ]
        ),
        onTaskTap: { _ in }
    )
    .padding(20)
    .background(MomensColor.uiBackground)
}

#Preview("TaskSection - 빈 상태") {
    TaskSection(
        section: TaskSectionUiModel(type: .done, tasks: []),
        onTaskTap: { _ in }
    )
    .padding(20)
    .background(MomensColor.uiBackground)
}
