import SwiftUI

struct SignalSortSelector: View {
    let sortType: MomensSignalSortType
    let onSortTap: () -> Void

    var body: some View {
        Button(action: onSortTap) {
            HStack(spacing: 2) {
                Text(sortType.title)
                    .momensFont(.bodyB12)

                Image("ic_down")
                    .renderingMode(.template)
                    .resizable()
                    .frame(width: 16, height: 16)
            }
            .foregroundStyle(MomensColor.gray600)
        }
        .buttonStyle(MomensNoEffectButtonStyle())
    }
}
