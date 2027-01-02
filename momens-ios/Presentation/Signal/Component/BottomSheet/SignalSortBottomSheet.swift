import SwiftUI

struct SignalSortBottomSheet: View {
    let selectedSort: SignalSortType
    let onSelect: (SignalSortType) -> Void
    let onDismiss: () -> Void

    private let sortOptions: [SignalSortType] = [.minsuUrgency, .newestFirst, .oldestFirst]

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("시그널 정렬")
                .momensFont(.bodyB16)
                .foregroundStyle(MomensColor.black)
            VStack(spacing: 8) {
                ForEach(sortOptions, id: \.self) { sort in
                    sortButton(sort)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func sortButton(_ sort: SignalSortType) -> some View {
        let isSelected = selectedSort == sort

        return Button {
            onSelect(sort)
            onDismiss()
        } label: {
            Text(sort.title)
                .momensFont(.bodyM14)
                .foregroundStyle(isSelected ? MomensColor.primary100 : MomensColor.gray600)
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
    @State private var selectedSort: SignalSortType = .newestFirst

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
