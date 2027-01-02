import SwiftUI

struct CoachmarkOverlay: View {
    let step: OnboardingCoachmarkStep
    let targets: [OnboardingCoachmarkStep: Anchor<CGRect>]
    let onNextTap: () -> Void

    private let horizontalMargin: CGFloat = 16
    private let bubbleGap: CGFloat = 15

    var body: some View {
        GeometryReader { proxy in
            if let anchor = targets[step] {
                let target = proxy[anchor]
                let insets = step.highlightInsets
                let highlight = CGRect(
                    x: target.minX - insets.leading,
                    y: target.minY - insets.top,
                    width: target.width + insets.leading + insets.trailing,
                    height: target.height + insets.top + insets.bottom
                )

                ZStack(alignment: .topLeading) {
                    CoachmarkDimShape(hole: highlight)
                        .fill(MomensColor.uiBlackBackground, style: FillStyle(eoFill: true))
                        .contentShape(.rect)
                        .onTapGesture {}

                    RoundedRectangle(cornerRadius: 8)
                        .stroke(MomensColor.primary50, lineWidth: 1)
                        .frame(width: highlight.width, height: highlight.height)
                        .offset(x: highlight.minX, y: highlight.minY)
                        .allowsHitTesting(false)

                    CoachmarkBubble(step: step, onNextTap: onNextTap)
                        .frame(width: proxy.size.width - horizontalMargin * 2)
                        .offset(x: horizontalMargin, y: highlight.maxY + bubbleGap)
                }
            }
        }
        .ignoresSafeArea()
    }
}

private struct CoachmarkDimShape: Shape {
    let hole: CGRect

    func path(in rect: CGRect) -> Path {
        var path = Path(rect)
        path.addRoundedRect(in: hole, cornerSize: CGSize(width: 8, height: 8))
        return path
    }
}
