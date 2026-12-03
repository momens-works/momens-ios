import SwiftUI

struct SignalPageTitle: View {
    let onProfileClick: () -> Void
    var avatarUrl: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            MomensDefaultHeader(
                onProfileClick: onProfileClick,
                backgroundColor: MomensColor.uiBackground,
                avatarUrl: avatarUrl
            )

            VStack(alignment: .leading, spacing: 4) {
                Text("오늘 확인해야 할 시그널")
                    .momensFont(.titleB20)
                    .foregroundStyle(MomensColor.black)

                Text("프로젝트의 의사결정에 영향을 줄 수 있는 변화입니다.")
                    .momensFont(.bodyM14)
                    .foregroundStyle(MomensColor.gray500)
            }
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 16)
            .padding(.bottom, 12)
        }
        .background(MomensColor.uiBackground)
    }
}

#Preview("Page Title - Signal Header") {
    SignalPageTitle(
        onProfileClick: {}
    )
}
