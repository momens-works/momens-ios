import SwiftUI

enum MomensSignalSortType: CaseIterable, Hashable {
    case minsuUrgency
    case newest
    case oldest

    var title: String {
        switch self {
        case .minsuUrgency: "민수 시급도순"
        case .newest: "최신순"
        case .oldest: "오래된 순"
        }
    }
}

struct SignalSortBottomSheet: View {
    let selectedSort: MomensSignalSortType
    let onSelect: (MomensSignalSortType) -> Void
    let onDismiss: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("시그널 정렬")
                .momensFont(.bodyB16)
                .foregroundStyle(MomensColor.black)
            VStack(spacing: 8) {
                ForEach(MomensSignalSortType.allCases, id: \.self) { sort in
                    sortButton(sort)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func sortButton(_ sort: MomensSignalSortType) -> some View {
        let isSelected = selectedSort == sort

        return Button {
            onSelect(sort)
            onDismiss()
        } label: {
            Text(sort.title)
                .momensFont(.bodyM14)
                .foregroundStyle(isSelected ? MomensColor.primary100 : MomensColor.gray500)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 12)
                .padding(.vertical, 12)
                .background(
                    isSelected ? MomensColor.primary10 : MomensColor.white,
                    in: RoundedRectangle(cornerRadius: 8)
                )
        }
        .buttonStyle(MomensNoEffectButtonStyle())
    }
}

private struct SignalSortBottomSheetPreview: View {
    @State private var isPresented = true
    @State private var selectedSort: MomensSignalSortType = .newest

    var body: some View {
        MomensColor.uiBackground
            .ignoresSafeArea()
            .momensBottomSheet(isPresented: $isPresented) {
                SignalSortBottomSheet(
                    selectedSort: selectedSort,
                    onSelect: { sort in selectedSort = sort },
                    onDismiss: { isPresented = false }
                )
                .padding(.horizontal, 20)
                .padding(.bottom, 16)
            }
    }
}

#Preview("SignalSortBottomSheet") {
    SignalSortBottomSheetPreview()
}
