import SwiftUI

struct MomensChipButton: View {
    let label: String
    let action: () -> Void
    var count: Int?
    let typography: MomensTypography
    let textColor: Color
    let backgroundColor: Color
    var usesNoEffectStyle = false

    @ViewBuilder
    var body: some View {
        if usesNoEffectStyle {
            chipButton.buttonStyle(MomensNoEffectButtonStyle())
        } else {
            chipButton.buttonStyle(.plain)
        }
    }

    private var chipButton: some View {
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
    }
}
