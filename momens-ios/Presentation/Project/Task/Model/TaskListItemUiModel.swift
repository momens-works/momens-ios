struct TaskListItemUiModel: Identifiable, Equatable {
    private static let titleCharacterLimit = 15

    let id: String
    let title: String
    let roles: [String]
    let assignee: String?
    let dueDate: String?
    let priority: MomensImportantStatusLevel
    let attachmentCount: Int

    var displayTitle: String {
        guard title.count > Self.titleCharacterLimit else { return title }
        return String(title.prefix(Self.titleCharacterLimit)) + "..."
    }
}
