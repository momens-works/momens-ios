enum MomensSourceType: CaseIterable, Equatable {
    case slack
    case github
    case figma
    case file

    var text: String {
        switch self {
        case .slack: "슬랙"
        case .github: "Github"
        case .figma: "피그마"
        case .file: "파일"
        }
    }

    var displayName: String {
        switch self {
        case .slack: "Slack"
        case .github: "GitHub"
        case .figma: "Figma"
        case .file: "File"
        }
    }

    var iconAssetName: String {
        switch self {
        case .slack: "ic_slack"
        case .github: "ic_github"
        case .figma: "ic_figma"
        case .file: "ic_file"
        }
    }
}
