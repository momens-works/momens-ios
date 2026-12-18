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

enum TaskFilterUiModel: Equatable {
    case assignee([TaskFilterAssigneeUiModel])
    case role([String])
    case dueDate(CalendarSelection)
    case priority([MomensImportantStatusLevel])

    static let unselected: [TaskFilterUiModel] = [
        .assignee([]),
        .role([]),
        .dueDate(.empty),
        .priority([])
    ]

    var kind: TaskFilterKind {
        switch self {
        case .assignee: .assignee
        case .role: .role
        case .dueDate: .dueDate
        case .priority: .priority
        }
    }

    var isSelected: Bool {
        switch self {
        case .assignee(let assignees): !assignees.isEmpty
        case .role(let roles): !roles.isEmpty
        case .dueDate(let selection): selection != .empty
        case .priority(let levels): !levels.isEmpty
        }
    }

    var displayText: String {
        switch self {
        case .assignee(let assignees):
            Self.firstWithAdditionalCount(assignees.map(\.name), fallback: kind.label)
        case .role(let roles):
            Self.firstWithAdditionalCount(roles, fallback: kind.label)
        case .dueDate(let selection):
            switch selection {
            case .empty:
                kind.label
            case .single(let day):
                Self.dateText(day)
            case .range(let days):
                "\(Self.dateText(days.lowerBound))-\(Self.dateText(days.upperBound))"
            }
        case .priority(let levels):
            Self.firstWithAdditionalCount(levels.map(\.title), fallback: kind.label)
        }
    }

    private static func firstWithAdditionalCount(_ values: [String], fallback: String) -> String {
        guard let first = values.first else { return fallback }
        return values.count > 1 ? "\(first) +\(values.count - 1)" : first
    }

    private static func dateText(_ day: CalendarDay) -> String {
        "\(day.month)/\(day.day)"
    }
}
