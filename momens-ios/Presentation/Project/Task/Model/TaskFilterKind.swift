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
