import SwiftUI

struct BriefView: View {
    @State private var viewModel: BriefViewModel

    init(viewModel: BriefViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        BriefScreen(
            uiState: viewModel.uiState,
            onProfileTap: {},
            onFilterTap: viewModel.selectSignalFilter,
            onSummaryExpandedChange: viewModel.setSignalSummaryExpanded,
            onSummaryLoadMore: viewModel.loadMoreSignalSummary
        )
        .toolbar(.hidden, for: .navigationBar)
    }
}

#Preview("BriefView") {
    BriefView(viewModel: BriefViewModel())
}
