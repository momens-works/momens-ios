struct TaskSectionUiModel: Identifiable, Equatable {
    let type: MomensStatusEditType
    let tasks: [TaskListItemUiModel]

    var id: MomensStatusEditType { type }
}
