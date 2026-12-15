import SwiftUI

struct SignalFilterChips: View {
    let selectedFilter: MomensSignalFilterType
    let onFilterTap: (MomensSignalFilterType) -> Void

    // 브리프랑 순서가 다름 ,, 물어봐야지 ,,
    private let filterOrder: [MomensSignalFilterType] = [.all, .risk, .question, .change, .decision]

    var body: some View {
        ScrollView(.horizontal) {
            HStack(spacing: 8) {
                ForEach(filterOrder, id: \.self) { filter in
                    SignalFilterChipButton(
                        filter: filter,
                        isSelected: selectedFilter == filter,
                        action: { onFilterTap(filter) }
                    )
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
        .scrollIndicators(.hidden)
    }
}
