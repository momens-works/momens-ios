import SwiftUI

struct MomensChipButton: View {
    let label: String
    let action: () -> Void
    var count: Int?
    let typography: MomensTypography
    let textColor: Color
    let backgroundColor: Color
    var body: some View {
        Button(action: action) {
            HStack(spacing: 4) {
                Text(label)

                if let count, count > 0 {
                    Text("\(count)")
                }
            }
            .momensFont(typography)
            .foregroundStyle(textColor)
            .padding(.horizontal, 12)
            .padding(.vertical, 4)
            .background(backgroundColor, in: .capsule)
        }
        .buttonStyle(MomensNoEffectButtonStyle())
    }
}

#Preview("MomensChipButton - Variants") {
    VStack(alignment: .leading, spacing: 10) {
        MomensChipButton(label: MomensSignalFilterType.all.label, action: {}, count: 0, type: .white)
        MomensChipButton(label: MomensSignalFilterType.all.label, action: {}, count: 2, type: .black)
        MomensChipButton(label: MomensSignalFilterType.risk.label, action: {}, count: 2, type: .red)
        MomensChipButton(label: MomensSignalFilterType.change.label, action: {}, count: 2, type: .yellow)
        MomensChipButton(label: MomensSignalFilterType.question.label, action: {}, count: 2, type: .mint)
        MomensChipButton(label: MomensSignalFilterType.decision.label, action: {}, count: 2, type: .purple)
    }
}
