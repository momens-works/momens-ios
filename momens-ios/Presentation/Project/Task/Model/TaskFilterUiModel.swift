struct TaskFilterUiModel: Equatable {
    let kind: TaskFilterKind
    private let selection: Selection

    private enum Selection: Equatable {
        case assignee([TaskFilterAssigneeUiModel], includesUnassigned: Bool)
        case role([TaskRole])
        case dueDate(CalendarSelection, isUnassigned: Bool)
        case priority([MomensImportantStatusLevel])
    }

    static func assignee(_ values: [TaskFilterAssigneeUiModel], includesUnassigned: Bool = false) -> Self {
        Self(kind: .assignee, selection: .assignee(values, includesUnassigned: includesUnassigned))
    }

    static func role(_ values: [TaskRole]) -> Self {
        Self(kind: .role, selection: .role(values))
    }

    static func dueDate(_ value: CalendarSelection, isUnassigned: Bool = false) -> Self {
        Self(kind: .dueDate, selection: .dueDate(isUnassigned ? .empty : value, isUnassigned: isUnassigned))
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
        case .assignee(let assignees, let includesUnassigned): !assignees.isEmpty || includesUnassigned
        case .role(let roles): !roles.isEmpty
        case .dueDate(let selection, let isUnassigned): selection != .empty || isUnassigned
        case .priority(let levels): !levels.isEmpty
        }
    }

    var displayText: String {
        switch selection {
        case .assignee(let assignees, let includesUnassigned):
            if let first = assignees.first {
                first.name.withAdditionalCount(assignees.count + (includesUnassigned ? 1 : 0))
            } else {
                includesUnassigned ? "미지정" : kind.label
            }
        case .role(let roles):
            roles.first?.title.withAdditionalCount(roles.count) ?? kind.label
        case .dueDate(_, isUnassigned: true):
            "미지정"
        case .dueDate(let selection, isUnassigned: false):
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
