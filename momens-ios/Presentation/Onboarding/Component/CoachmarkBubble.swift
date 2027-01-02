import SwiftUI

struct CoachmarkBubble: View {
    let step: OnboardingCoachmarkStep
    let onNextTap: () -> Void

    private static let arrowHeight: CGFloat = 12

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            VStack(alignment: .leading, spacing: 4) {
                Text(step.title)
                    .momensFont(.bodyB16)
                    .foregroundStyle(MomensColor.gray900)

                Text(step.description)
                    .momensFont(.bodyM12)
                    .foregroundStyle(MomensColor.gray600)
                    .fixedSize(horizontal: false, vertical: true)
            }

            HStack {
                Text(step.pageText)
                    .momensFont(.bodyM12)
                    .foregroundStyle(MomensColor.gray300)

                Spacer(minLength: 0)

                MomensButton(text: step.buttonText, action: onNextTap, type: .primary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 20)
        .padding(.top, 16 + Self.arrowHeight)
        .padding(.bottom, 16)
        .background(
            CoachmarkBubbleShape(arrowHeight: Self.arrowHeight)
                .fill(MomensColor.white)
        )
    }
}

private struct CoachmarkBubbleShape: Shape {
    let arrowHeight: CGFloat

    private let arrowCenterX: CGFloat = 36
    private let arrowHalfWidth: CGFloat = 12
    private let cornerRadius: CGFloat = 8

    func path(in rect: CGRect) -> Path {
        let body = CGRect(
            x: rect.minX,
            y: rect.minY + arrowHeight,
            width: rect.width,
            height: rect.height - arrowHeight
        )
        var path = Path(roundedRect: body, cornerRadius: cornerRadius)

        path.move(to: CGPoint(x: arrowCenterX - arrowHalfWidth, y: body.minY))
        path.addLine(to: CGPoint(x: arrowCenterX, y: rect.minY))
        path.addLine(to: CGPoint(x: arrowCenterX + arrowHalfWidth, y: body.minY))
        path.closeSubpath()
        return path
    }
}

#Preview("CoachmarkBubble") {
    VStack(spacing: 24) {
        ForEach(OnboardingCoachmarkStep.allCases, id: \.self) { step in
            CoachmarkBubble(step: step, onNextTap: {})
        }
    }
    .padding(16)
    .background(MomensColor.uiBlackBackground)
}
