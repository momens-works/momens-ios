import SwiftUI

struct SignInScreen: View {
    let isGoogleLoginEnabled: Bool
    let onGoogleLoginTap: () -> Void

    var body: some View {
        GeometryReader { proxy in
            VStack(spacing: 0) {
                MomensLogo()
                    .padding(.top, MomensLogo.topPadding(in: proxy.size.height))

                Spacer()

                MomensCtaButton(action: onGoogleLoginTap, type: .login, isEnabled: isGoogleLoginEnabled) {
                    HStack(spacing: 8) {
                        Image("ic_google")

                        Text("Continue with Google")
                            .foregroundStyle(MomensColor.gray700)
                            .momensFont(.bodyB16)
                    }
                }

                Text("계속하면 서비스 약관과 개인정보 처리방침에 동의하게 됩니다.")
                    .foregroundStyle(MomensColor.gray200)
                    .momensFont(.captionM10)
                    .multilineTextAlignment(.center)
                    .padding(.top, 15)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 22)
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
        .background(MomensColor.primary100)
    }
}

#Preview("SignInScreen") {
    SignInScreen(isGoogleLoginEnabled: true, onGoogleLoginTap: {})
}
