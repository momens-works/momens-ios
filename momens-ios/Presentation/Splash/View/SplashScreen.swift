import SwiftUI

struct SplashScreen: View {
    var body: some View {
        GeometryReader { proxy in
            MomensLogo()
                .padding(.top, MomensLogo.topPadding(in: proxy.size.height))
                .frame(width: proxy.size.width, height: proxy.size.height, alignment: .top)
        }
        .background(MomensColor.primary100)
    }
}

#Preview("SplashScreen") {
    SplashScreen()
}
