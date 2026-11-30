import Observation

@Observable
final class BriefViewModel {
    private(set) var uiState = BriefUiState.sample
}
