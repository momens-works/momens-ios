import SwiftUI

struct SignalDetailActions: View {
    let onDelete: () -> Void
    let onMarkReviewed: () -> Void
    let onRegisterTask: () -> Void

    var body: some View {
        HStack(spacing: 8) {
            Button(action: onDelete) {
                Image("ic_trash")
                    .renderingMode(.template)
                    .resizable()
                    .frame(width: 24, height: 24)
                    .padding(16)
                    .foregroundStyle(MomensColor.gray500)
                    .background(MomensColor.gray100, in: RoundedRectangle(cornerRadius: 8))
                    .overlay {
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(MomensColor.gray200, lineWidth: 1)
                    }
            }
            .buttonStyle(MomensNoEffectButtonStyle())
            .accessibilityLabel("시그널 삭제")

            MomensCtaButton(action: onMarkReviewed, type: .cancel) {
                Text("검토 완료")
                    .momensFont(.bodyB16)
                    .frame(height: 24)
                    .padding(.horizontal, 4)
                    .foregroundStyle(MomensColor.white)
            }

            MomensCtaButton(action: onRegisterTask) {
                Text("태스크 등록")
                    .momensFont(.bodyB16)
                    .frame(height: 24)
                    .foregroundStyle(MomensColor.white)
            }
        }
    }
}

#Preview("SignalDetailActions") {
    SignalDetailActions(
        onDelete: {},
        onMarkReviewed: {},
        onRegisterTask: {}
    )
    .frame(width: 320)
    .padding(.horizontal, 20)
}
