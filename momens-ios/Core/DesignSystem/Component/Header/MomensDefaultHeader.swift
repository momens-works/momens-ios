import Kingfisher
import SwiftUI

struct MomensDefaultHeader: View {
    let onProfileClick: () -> Void
    var backgroundColor: Color = .clear
    var avatarUrl: String?

    private var avatar: URL? {
        avatarUrl.flatMap { URL(string: $0) }
    }

    var body: some View {
        HStack {
            Image("ic_momens_logo")

            Spacer()

            Button(action: onProfileClick) {
                KFImage(avatar)
                    .placeholder {
                        Circle()
                            .fill(MomensColor.primary50)
                            .frame(width: 30, height: 30)
                            .overlay {
                                Image("ic_person")
                                    .resizable()
                                    .renderingMode(.template)
                                    .foregroundStyle(MomensColor.white)
                                    .frame(width: 21.176, height: 21.176)
                            }
                    }
                    .resizable()
                    .scaledToFill()
                    .frame(width: 30, height: 30)
                    .background(MomensColor.primary50, in: .circle)
                    .clipShape(.circle)
                    .frame(minWidth: 44, minHeight: 44, alignment: .trailing)
                    .contentShape(.rect)
            }
            .buttonStyle(MomensNoEffectButtonStyle())
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 5)
        .frame(maxWidth: .infinity)
        .background(backgroundColor)
    }
}

#Preview("MomensDefaultHeader") {
    MomensDefaultHeader(onProfileClick: {}, backgroundColor: MomensColor.white)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(MomensColor.gray100)
}
