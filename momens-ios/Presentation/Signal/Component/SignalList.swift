import SwiftUI

struct SignalList: View {
    let signals: [SignalCardUiModel]
    let onSignalTap: (SignalCardUiModel) -> Void

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 12) {
                ForEach(signals) { signal in
                    SignalCard(
                        type: signal.type,
                        title: signal.title,
                        impact: signal.impact,
                        onTap: {
                            onSignalTap(signal)
                        }
                    )
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 16)
            .padding(.bottom, 96)
        }
    }
}

private let signalListPreviewItems: [SignalCardUiModel] = [
    SignalCardUiModel(
        id: "signal-1",
        type: .risk,
        title: "Android 13+ 권한 요청 플로우에서 이탈 가능성 발견",
        impact: "MVP 완료율과 온보딩 품질에 영향을 줄 수 있습니다."
    ),
    SignalCardUiModel(
        id: "signal-2",
        type: .change,
        title: "권한 요청 문구 변경",
        impact: "사용자의 권한 요청 이해도에 영향을 줄 수 있습니다."
    )
]

#Preview("SignalList - 기본") {
    SignalList(
        signals: signalListPreviewItems,
        onSignalTap: { _ in }
    )
    .background(MomensColor.uiBackground)
}

#Preview("SignalList - 빈 목록") {
    SignalList(
        signals: [],
        onSignalTap: { _ in }
    )
    .background(MomensColor.uiBackground)
}
