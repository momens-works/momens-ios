import SwiftUI

// 흠 이건 모델로 넣을까 -> 승재오빠의 시그널 부분 구현한걸 보긴 했는데 뭔가 바텀시트가 하나 추가돼서 이걸 바텀시트들을 따ㅗㄹ 관리하는게 나을거같다는 생각으로 이렇게 만듦,.,,
struct SignalDetailEvidence : Identifiable{
    let id : String
    let source : MomensSourceType
    let time : String
    let items : [SignalAccordionItem]
}

struct SignalDetailBottomSheet: View {
    let type : MomensSignalTagType
    let status : String
    let title : String
    let impact : String
    let evidence : [SignalDetailEvidence]
    let minsuMessage : String
    
       let onDelete: () -> Void
       let onMarkReviewed: () -> Void
       let onRegisterTask: () -> Void
// 여기 12/16 다시 보기
    var body: some View {
        VStack(spacing : 0){
            ScrollView{
                VStack(alignment: .leading, spacing : 20){
                    SignalDetailSummary(
                        type: type,
                        status: status,
                        title: title,
                        impact: impact
                    )
                    SignalDetailEvidenceSection(evidence: evidence)
                    MomensTextBox(text : minsuMessage)
                }
                .padding(.horizontal,16)
                .padding(.top, 16)
                .padding(.bottom, 20)
            }
            .scrollIndicators(.hidden)
            
            SignalDetailActions(
                onDelete: onDelete,
                onMarkReviewed: onMarkReviewed,
                onRegisterTask: onRegisterTask
            )
                .padding(.horizontal,20)
                .padding(.top, 12)
                .background(MomensColor.white)
        }
    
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
                        SignalDetailEvidence(
                            id: "figma",
                            source: .figma,
                            time: "00분 전",
                            items: [
                                .init(id: "target", title: "대상", value: "권한 요청 화면"),
                                .init(id: "change", title: "변화", value: "권한 요청 단계 이탈률이 오른 것으로 보임"),
                                .init(id: "impact", title: "영향", value: "회원가입 완료율이 떨어질 수 있음")
                            ]
                        ),
                        SignalDetailEvidence(
                            id: "file",
                            source: .file,
                            time: "00분 전",
                            items: [
                                .init(id: "target", title: "대상", value: "권한 요청 화면"),
                                .init(id: "change", title: "변화", value: "권한 요청 단계 이탈률이 오른 것으로 보임"),
                                .init(id: "impact", title: "영향", value: "회원가입 완료율이 떨어질 수 있음")
                            ]
                        ),
                        SignalDetailEvidence(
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
