import SwiftUI

struct SignalDetailSummary: View {
    let type: MomensSignalTagType
    let status: String
    let title: String
    let impact: String

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                MomensSignalTag(type: type)

                Text(status)
                    .momensFont(.bodyM12)
                    .foregroundStyle(MomensColor.gray400)

            }

            VStack(alignment: .leading, spacing: 8) {
                Text(title)
                    .momensFont(.bodyB16)
                    .foregroundStyle(MomensColor.black)
                    .fixedSize(horizontal: false, vertical: true)

                Text(impact)
                    .momensFont(.bodyM14)
                    .foregroundStyle(MomensColor.gray500)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}
