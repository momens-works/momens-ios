import SwiftUI

struct MomensSignalTag: View {
    let type: MomensSignalTagType
    var typography: MomensTypography = .captionB11

    var body: some View {
        Text(type.label)
            .momensFont(typography)
            .foregroundStyle(MomensColor.white)
            .padding(.horizontal, 12)
            .padding(.vertical, 1)
            .background(type.color, in: .rect(cornerRadius: 4))
    }
}

#Preview("Signal Tag Types") {
    HStack(spacing: 8) {
        ForEach(MomensSignalTagType.allCases, id: \.self) { type in
            MomensSignalTag(type: type)
        }
    }
    .padding(16)
}
