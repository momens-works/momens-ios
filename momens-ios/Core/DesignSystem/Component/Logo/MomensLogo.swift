import SwiftUI

struct MomensLogo: View {
    static func topPadding(in containerHeight: CGFloat) -> CGFloat {
        (containerHeight - 165) * 145 / 527
    }

    var body: some View {
        VStack(spacing: 15) {
            Image("ic_login_logo")
                .accessibilityLabel("Momens")

            Text("프로젝트 컨텍스트 워크스페이스")
                .foregroundStyle(MomensColor.white)
                .momensFont(.bodyB12)
        }
    }
}

#Preview("MomensLogo") {
    MomensLogo()
        .padding(20)
        .background(MomensColor.primary100)
}
