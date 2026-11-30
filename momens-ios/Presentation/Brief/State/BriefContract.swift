struct BriefUiState: Equatable {
    let project: BriefProjectUiModel
    let signalCount: Int
    let signalSummary: String
    let priorities: [BriefPriorityUiModel]
}

extension BriefUiState {
    static let sample = BriefUiState(
        project: BriefProjectUiModel(
            id: "30d9e9fe-f43b-4097-a88e-dc19f0a5b025",
            name: "Q2 Activation Readiness",
            targetDate: "6월 30일",
            progress: 0.64,
            summary: "목표일까지 Q2 Activation Readiness 범위의 회원 가입 MVP를 안정적으로 릴리즈한다."
        ),
        signalCount: 6,
        signalSummary: "Android 권한 요청 이슈가 발견되었으며, 소셜 로그인은 MVP 범위에서 제외되었습니다. "
            + "이메일 회원가입과 온보딩 이탈 개선이 우선적으로 필요합니다.",
        priorities: [
            BriefPriorityUiModel(rank: 1, title: "이메일 회원가입 완료율 개선", taskId: "27afd507"),
            BriefPriorityUiModel(rank: 2, title: "Android 13+ 권한 요청 플로우 정비", taskId: "4c8e1f23"),
            BriefPriorityUiModel(rank: 3, title: "온보딩 이탈 구간 계측 추가", taskId: "9d0a2b34"),
            BriefPriorityUiModel(rank: 4, title: "소셜 로그인 제외 범위 QA", taskId: "1e2f3a45")
        ]
    )
}
