import SwiftUI

struct TaskBottomSheetActions: View {
    var resetTitle = "초기화"
    var applyTitle = "적용하기"
    var isApplyEnabled = true
    let onReset: () -> Void
    let onApply: () -> Void

    var body: some View {
        HStack(spacing: 8) {
            MomensCtaButton(action: onReset, type: .cancel) {
                Text(resetTitle)
                    .momensFont(.bodyB16)
                    .foregroundStyle(MomensColor.white)
            }
            MomensCtaButton(action: onApply, isEnabled: isApplyEnabled) {
                Text(applyTitle)
                    .momensFont(.bodyB16)
                    .foregroundStyle(MomensColor.white)
            }
        }
    }
}

#Preview("TaskBottomSheetActions") {
    TaskBottomSheetActions(onReset: {}, onApply: {})
        .padding(16)
}
