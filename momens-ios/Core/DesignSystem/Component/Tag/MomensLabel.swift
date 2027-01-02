import SwiftUI

struct MomensLabel: View {
    enum Style {
        case detail
        case list
    }

    let text: String
    var style: Style = .detail

    var body: some View {
        Text(text)
            .momensFont(style == .detail ? .captionB10 : .bodyM12)
            .foregroundStyle(style == .detail ? MomensColor.gray600 : MomensColor.gray700)
            .padding(.horizontal, style == .detail ? 12 : 10)
            .padding(.vertical, style == .detail ? 1 : 4)
            .background(
                style == .detail ? MomensColor.white : MomensColor.gray100,
                in: .rect(cornerRadius: 4)
            )
    }
}

#Preview("MomensLabel - Styles") {
    VStack(alignment: .leading, spacing: 20) {
        MomensLabel(text: "PM +2", style: .list)
        MomensLabel(text: "혜민", style: .list)
        MomensLabel(text: "iOS", style: .list)
    }
    .padding(10)
}
