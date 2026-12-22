import SwiftUI

struct SignalDetailBottomSheet: View {
    let type: MomensSignalTagType
    let status: String
    let title: String
    let impact: String
    let evidence: [SignalDetailEvidenceUiModel]
    let minsuMessage: String

    let onDelete: () -> Void
    let onMarkReviewed: () -> Void
    let onRegisterTask: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            ViewThatFits(in: .vertical) {
                detailContent

                ScrollView {
                    detailContent
                }
                .scrollBounceBehavior(.basedOnSize)
            }
            .frame(maxHeight: UIScreen.main.bounds.height * 0.7)
            .padding(.bottom, 20)

            SignalDetailActions(
                onDelete: onDelete,
                onMarkReviewed: onMarkReviewed,
                onRegisterTask: onRegisterTask
            )
        }
        .padding(.top, 16)
        .padding(.bottom, 20)
        .padding(.horizontal, 20)
        .background(MomensColor.white)
    }

    private var detailContent: some View {
        VStack(alignment: .leading, spacing: 20) {
            SignalDetailSummary(
                type: type,
                status: status,
                title: title,
                impact: impact
            )
            SignalDetailEvidenceSection(evidence: evidence)
            MomensTextBox(text: minsuMessage)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

private struct SignalDetailBottomSheetPreview: View {
    @State private var isPresented = true

    var body: some View {
        MomensColor.uiBackground
            .ignoresSafeArea()
            .momensBottomSheet(isPresented: $isPresented) {
                SignalDetailBottomSheet(
                    type: .risk,
                    status: "Needs action",
                    title: "Android 13+ 권한 요청 플로우에서 이탈 가능성 발견",
                    impact: "MVP 완료율과 온보딩 품질에 영향을 줄 수 있습니다.",
                    evidence: [
                        SignalDetailEvidenceUiModel(
                            id: "figma",
                            source: .figma,
                            time: "00분 전",
                            items: [
                                .init(id: "target", title: "대상", value: "권한 요청 화면"),
                                .init(id: "change", title: "변화", value: "권한 요청 단계 이탈률이 오른 것으로 보임"),
                                .init(id: "impact", title: "영향", value: "회원가입 완료율이 떨어질 수 있음")
                            ]
                        ),
                        SignalDetailEvidenceUiModel(
                            id: "file",
                            source: .file,
                            time: "00분 전",
                            items: [
                                .init(id: "target", title: "대상", value: "권한 요청 화면"),
                                .init(id: "change", title: "변화", value: "권한 요청 단계 이탈률이 오른 것으로 보임"),
                                .init(id: "impact", title: "영향", value: "회원가입 완료율이 떨어질 수 있음")
                            ]
                        ),
                        SignalDetailEvidenceUiModel(
                            id: "github",
                            source: .github,
                            time: "00분 전",
                            items: []
                        )
                    ],
                    minsuMessage: "내용이 들어갈 공간입니다",
                    onDelete: {},
                    onMarkReviewed: {},
                    onRegisterTask: {}
                )
            }
    }
}

#Preview("SignalDetailBottomSheet") {
    SignalDetailBottomSheetPreview()
}
