import SwiftUI

struct BriefChipButton: View {
    let label: String
    let action: () -> Void
    var count: Int?
    var type: MomensChipButtonType = .white

    var body: some View {
        MomensChipButton(
            label: label,
            action: action,
            count: count,
            typography: .captionM10,
            textColor: type.textColor,
            backgroundColor: type.backgroundColor
        )
    }
}

#Preview("BriefChipButton - Variants") {
    VStack(alignment: .leading, spacing: 10) {
        BriefChipButton(label: MomensSignalFilterType.all.label, action: {}, count: 0, type: .white)
        BriefChipButton(label: MomensSignalFilterType.all.label, action: {}, count: 2, type: .black)
        BriefChipButton(label: MomensSignalFilterType.decision.label, action: {}, count: 2, type: .purple)
        BriefChipButton(label: MomensSignalFilterType.risk.label, action: {}, count: 2, type: .red)
        BriefChipButton(label: MomensSignalFilterType.change.label, action: {}, count: 2, type: .yellow)
        BriefChipButton(label: MomensSignalFilterType.question.label, action: {}, count: 2, type: .mint)
    }
    .padding(16)
    .background(MomensColor.gray500)
}
