import Observation

@Observable
final class BriefViewModel {
    private(set) var uiState = BriefUiState.fake

    func selectSignalFilter(_ type: MomensSignalFilterType) {
        uiState.signalSummary.selectedFilterType = type
        uiState.signalSummary.isExpanded = false
        uiState.signalSummary.items = type == .all
            ? BriefUiState.fakeSignalItems
            : BriefUiState.fakeSignalItems.filter { $0.type.rawValue == type.rawValue }
    }

    func setSignalSummaryExpanded(_ isExpanded: Bool) {
        uiState.signalSummary.isExpanded = isExpanded
    }

    func loadMoreSignalSummary() {
        if !uiState.signalSummary.isExpanded {
            uiState.signalSummary.isExpanded = true
        }
    }
}
