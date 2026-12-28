enum MomensSignalFilterType: String, CaseIterable, Hashable {
    case all
    case risk
    case change
    case question
    case decision

    var label: String {
        switch self {
        case .all:
            "All"
        case .risk:
            "Risk"
        case .change:
            "Change"
        case .question:
            "Question"
        case .decision:
            "Decision"
        }
    }
}
