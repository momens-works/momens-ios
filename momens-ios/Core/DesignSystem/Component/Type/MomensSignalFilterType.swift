enum MomensSignalFilterType: String, CaseIterable, Hashable {
    case all
    case change
    case decision
    case question
    case risk

    var label: String {
        switch self {
        case .all:
            "All"
        case .change:
            "Change"
        case .decision:
            "Decision"
        case .question:
            "Question"
        case .risk:
            "Risk"
        }
    }
}
