import SwiftUI

struct SignalFilterChipButton: View {
    let filter: MomensSignalFilterType
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        MomensChipButton(
            label: filter.label,
            action: action,
            typography: .bodyB12,
            textColor: isSelected ? MomensColor.white : MomensColor.gray400,
            backgroundColor: isSelected ? MomensColor.primary100 : MomensColor.white,
            usesNoEffectStyle: true
        )
    }
}
