import SwiftUI

struct TaskSectionList: View {
    let sections: [TaskSectionUiModel]
    let onTaskTap: (String) -> Void

    var body: some View {
        LazyVStack(alignment: .leading, spacing: 20) {
            ForEach(sections) { section in
                TaskStatusBox(section: section, onTaskTap: onTaskTap)
            }
        }
    }
}

#Preview("TaskSectionList - 상태별 섹션") {
    ScrollView {
        TaskSectionList(
            sections: [
                TaskSectionUiModel(
                    type: .backlog,
                    tasks: [
                        TaskListItemUiModel(
                            id: "backlog-1",
                            title: "태스크 화면 구조 설계",
                            roles: ["Design", "iOS"],
                            assignee: "혜민",
                            dueDate: "12/23",
                            priority: .medium,
                            attachmentCount: 1
                        )
                    ]
                ),
                TaskSectionUiModel(
                    type: .todo,
                    tasks: [
                        TaskListItemUiModel(
                            id: "todo-1",
                            title: "리스트 섹션과 필터 구현",
                            roles: ["iOS"],
                            assignee: "혜민",
                            dueDate: "12/19",
                            priority: .high,
                            attachmentCount: 2
                        )
                    ]
                ),
                TaskSectionUiModel(type: .inProgress, tasks: []),
                TaskSectionUiModel(type: .done, tasks: [])
            ],
            onTaskTap: { _ in }
        )
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
    }
    .background(MomensColor.uiBackground)
}
