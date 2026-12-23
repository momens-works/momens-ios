struct TaskListItemUiModel: Identifiable, Equatable {
    private static let titleCharacterLimit = 15

    let id: String
    let title: String
    let roles: [String]
    let assignee: String?
    let dueDate: String?
    let isOverdue: Bool
    let priority: MomensImportantStatusLevel
    let attachmentCount: Int

    var displayTitle: String {
        guard title.count > Self.titleCharacterLimit else { return title }
        return String(title.prefix(Self.titleCharacterLimit)) + "..."
    }

    var displayRole: String? {
        let roleOrder = ["pm", "design", "frontend", "backend"]
        return roles.enumerated().min { left, right in
            let leftOrder = roleOrder.firstIndex(of: left.element.lowercased()) ?? roleOrder.count
            let rightOrder = roleOrder.firstIndex(of: right.element.lowercased()) ?? roleOrder.count
            return leftOrder == rightOrder ? left.offset < right.offset : leftOrder < rightOrder
        }?.element
    }
}
