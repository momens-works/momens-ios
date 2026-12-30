struct OnboardingUiState: Equatable {
    var step: OnboardingCoachmarkStep
    let signals: [SignalCardUiModel]
}

extension OnboardingUiState {
    static let fake = OnboardingUiState(
        step: .signalTitle,
        signals: [
            SignalCardUiModel(
                id: "onboarding-1",
                type: .risk,
                title: "Android 13+ 권한 요청 플로우에서 이탈 가능성 발견",
                impact: "MVP 완료율과 온보딩 품질에 영향을 줄 수 있습니다.",
                sources: [.slack, .figma],
                evidenceCount: 3,
                relativeTime: "2시간 전"
            ),
            SignalCardUiModel(
                id: "onboarding-2",
                type: .change,
                title: "Android 13+ 권한 요청 플로우에서 이탈 가능성 발견",
                impact: "MVP 완료율과 온보딩 품질에 영향을 줄 수 있습니다.",
                sources: [.slack, .figma],
                evidenceCount: 3,
                relativeTime: "2시간 전"
            ),
            SignalCardUiModel(
                id: "onboarding-3",
                type: .change,
                title: "Android 13+ 권한 요청 플로우에서 이탈 가능성 발견",
                impact: "MVP 완료율과 온보딩 품질에 영향을 줄 수 있습니다.",
                sources: [.slack, .figma],
                evidenceCount: 3,
                relativeTime: "2시간 전"
            ),
            SignalCardUiModel(
                id: "onboarding-4",
                type: .change,
                title: "Android 13+ 권한 요청 플로우에서 이탈 가능성 발견",
                impact: "MVP 완료율과 온보딩 품질에 영향을 줄 수 있습니다.",
                sources: [.slack, .figma],
                evidenceCount: 3,
                relativeTime: "2시간 전"
            )
        ]
    )
}

enum OnboardingSideEffect {
    case navigateToSignal
}
