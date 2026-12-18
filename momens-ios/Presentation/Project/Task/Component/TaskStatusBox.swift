import SwiftUI

struct TaskStatusBox: View {
    let section: TaskSectionUiModel
    let onTaskTap: (String) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            MomensSectionTitle(
                section.type.label,
                detail: section.tasks.count.formatted(),
                iconAssetName: section.type.sectionIconAssetName
            )

            LazyVStack(spacing: 8) {
                ForEach(section.tasks) { task in
                    TaskListItem(item: task, onTap: onTaskTap)
                }
            }
        }
    }
}

private extension MomensStatusEditType {
    var sectionIconAssetName: String {
        switch self {
        case .backlog: "ic_backlog"
        case .todo: "ic_todo"
        case .inProgress: "ic_inprogress"
        case .done: "ic_done"
        case .canceled: "ic_canceled"
        }
    }
}

#Preview("TaskStatusBox - 목록") {
    TaskStatusBox(
        section: TaskSectionUiModel(
            type: .todo,
            tasks: [
                TaskListItemUiModel(
                    id: "task-1",
                    title: "태스크 목록 컴포넌트 구현",
                    roles: ["iOS", "Design"],
                    assignee: "혜민",
                    dueDate: "12/19",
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

#Preview("TaskStatusBox - 빈 상태") {
    TaskStatusBox(
        section: TaskSectionUiModel(type: .done, tasks: []),
        onTaskTap: { _ in }
    )
    .padding(20)
    .background(MomensColor.uiBackground)
}
