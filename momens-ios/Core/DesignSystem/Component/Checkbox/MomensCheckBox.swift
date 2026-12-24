import SwiftUI

struct MomensCheckBox: View {
    let isChecked: Bool
    let label: String
    let onCheckedChange: (Bool) -> Void

    var body: some View {
        Button {
            onCheckedChange(!isChecked)
        } label: {
            HStack(alignment: .top, spacing: 8) {
                Image(decorative: isChecked ? "ic_checkbox_fill" : "ic_checkbox_empty")
                    .renderingMode(.template)
                    .resizable()
                    .frame(width: 24, height: 24)
                    .foregroundStyle(isChecked ? MomensColor.primary50 : MomensColor.gray300)

                Text(label)
                    .momensFont(.bodyM12)
                    .foregroundStyle(MomensColor.gray800)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, max(0, (24 - MomensTypography.bodyM12.uiLineHeight) / 2))
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(MomensNoEffectButtonStyle())
    }
}

#Preview("MomensCheckBox - Multiline") {
    @Previewable @State var isChecked = false

    MomensCheckBox(
        isChecked: isChecked,
        label: "회원가입 에러 메시지 정책을 검토하고 화면에 반영한 결과를 확인합니다."
    ) {
        isChecked = $0
    }
    .frame(width: 240)
    .padding(20)
}

#Preview("MomensCheckBox - States") {
    @Previewable @State var isFirstChecked = false
    @Previewable @State var isSecondChecked = true
    @Previewable @State var isLongTextChecked = false

    VStack(alignment: .leading, spacing: 16) {
        MomensCheckBox(isChecked: isFirstChecked, label: "완료 기준 확인") {
            isFirstChecked = $0
        }

        MomensCheckBox(isChecked: isSecondChecked, label: "화면 반영 완료") {
            isSecondChecked = $0
        }

        MomensCheckBox(
            isChecked: isLongTextChecked,
            label: "어쩌구어쩌구 반영어쩌구어쩌구 반영어쩌구어쩌구 반"
        ) {
            isLongTextChecked = $0
        }
    }
    .frame(width: 320, alignment: .leading)
    .padding(20)
}
