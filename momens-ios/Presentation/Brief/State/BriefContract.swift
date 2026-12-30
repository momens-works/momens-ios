struct BriefUiState: Equatable {
    let project: BriefProjectUiModel
    var signalSummary: BriefSignalSummaryUiModel
    let priorities: [BriefPriorityUiModel]
}

extension BriefUiState {
    static let fakeSignalItems: [BriefSignalItemUiModel] = [
        BriefSignalItemUiModel(id: "1", type: .risk, title: "Android 13+ 권한 요청 플로우 이탈 가능성"),
        BriefSignalItemUiModel(id: "2", type: .risk, title: "이메일 인증 메일 지연 가능성"),
        BriefSignalItemUiModel(id: "3", type: .change, title: "온보딩 화면 순서 변경"),
        BriefSignalItemUiModel(id: "4", type: .change, title: "회원가입 입력 항목 축소"),
        BriefSignalItemUiModel(id: "5", type: .question, title: "푸시 알림 정책 논의 필요"),
        BriefSignalItemUiModel(id: "6", type: .question, title: "로그인 유지 기간 결정 필요"),
        BriefSignalItemUiModel(id: "7", type: .decision, title: "소셜 로그인은 MVP 범위에서 제외"),
        BriefSignalItemUiModel(id: "8", type: .decision, title: "회원가입 MVP 범위 1차 확정")
    ]

    static let fake = BriefUiState(
        project: BriefProjectUiModel(
            id: "30d9e9fe-f43b-4097-a88e-dc19f0a5b025",
            name: "Q2 Activation Readiness",
            targetDate: "6월 30일",
            progress: 0.64,
            summary: "목표일까지 Q2 Activation Readiness 범위의 회원 가입 MVP를 안정적으로 릴리즈한다."
        ),
        signalSummary: BriefSignalSummaryUiModel(
            summary: "Android 권한 요청 이슈가 발견되었으며, 소셜 로그인은 MVP 범위에서 제외되었습니다. "
                + "이메일 회원가입과 온보딩 이탈 개선이 우선적으로 필요합니다.",
            filters: MomensSignalFilterType.allCases.map { type in
                BriefSignalSummaryFilter(
                    type: type,
                    label: type.label,
                    count: type == .all
                        ? fakeSignalItems.count
                        : fakeSignalItems.filter { $0.type.rawValue == type.rawValue }.count
                )
            },
            selectedFilterType: .all,
            items: fakeSignalItems,
            nextCursor: nil,
            isExpanded: false
        ),
        priorities: [
            BriefPriorityUiModel(rank: 1, title: "이메일 회원가입 완료율 개선", taskId: "27afd507"),
            BriefPriorityUiModel(rank: 2, title: "Android 13+ 권한 요청 플로우 정비", taskId: "4c8e1f23"),
            BriefPriorityUiModel(rank: 3, title: "온보딩 이탈 구간 계측 추가", taskId: "9d0a2b34"),
            BriefPriorityUiModel(rank: 4, title: "소셜 로그인 제외 범위 QA", taskId: "1e2f3a45")
        ]
    )
}
