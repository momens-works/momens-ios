import SwiftUI

struct TaskBottomSheetHeader: View {
    let title: String

    var body: some View {
        Text(title)
            .momensFont(.bodyB16)
            .foregroundStyle(MomensColor.black)
    }
}

#Preview("TaskBottomSheetHeader") {
    TaskBottomSheetHeader(title: "담당자 필터")
        .padding(16)
}
