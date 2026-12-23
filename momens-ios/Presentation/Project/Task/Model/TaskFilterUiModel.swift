enum TaskFilterKind: CaseIterable, Hashable {
    case assignee
    case role
    case dueDate
    case priority

    var label: String {
        switch self {
        case .assignee: "담당자"
        case .role: "역할"
        case .dueDate: "마감일"
        case .priority: "우선순위"
        }
    }
}

struct TaskFilterAssigneeUiModel: Identifiable, Equatable {
    let id: String
    let name: String
}

struct TaskFilterUiModel: Equatable {
    let kind: TaskFilterKind
    private let selection: Selection

    private enum Selection: Equatable {
        case assignee([TaskFilterAssigneeUiModel])
        case role([String])
        case dueDate(CalendarSelection)
        case priority([MomensImportantStatusLevel])
    }

    static func assignee(_ values: [TaskFilterAssigneeUiModel]) -> Self {
        Self(kind: .assignee, selection: .assignee(values))
    }

    static func role(_ values: [String]) -> Self {
        Self(kind: .role, selection: .role(values))
    }

    static func dueDate(_ value: CalendarSelection) -> Self {
        Self(kind: .dueDate, selection: .dueDate(value))
    }

    static func priority(_ values: [MomensImportantStatusLevel]) -> Self {
        Self(kind: .priority, selection: .priority(values))
    }

    static let unselected: [TaskFilterUiModel] = [
        .assignee([]),
        .role([]),
        .dueDate(.empty),
        .priority([])
    ]

    var isSelected: Bool {
        switch selection {
        case .assignee(let assignees): !assignees.isEmpty
        case .role(let roles): !roles.isEmpty
        case .dueDate(let selection): selection != .empty
        case .priority(let levels): !levels.isEmpty
        }
    }

    var displayText: String {
        switch selection {
        case .assignee(let assignees):
            assignees.first?.name.withAdditionalCount(assignees.count) ?? kind.label
        case .role(let roles):
            roles.first?.withAdditionalCount(roles.count) ?? kind.label
        case .dueDate(let selection):
            switch selection {
            case .empty:
                kind.label
            case .single(let day):
                day.toFilterText()
            case .range(let days):
                "\(days.lowerBound.toFilterText())-\(days.upperBound.toFilterText())"
            }
        case .priority(let levels):
            levels.first?.title.withAdditionalCount(levels.count) ?? kind.label
        }
    }
}
