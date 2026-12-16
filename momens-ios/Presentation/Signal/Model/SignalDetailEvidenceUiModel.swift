struct SignalDetailEvidenceUiModel: Identifiable, Equatable {
    let id: String
    let source: MomensSourceType
    let time: String
    let items: [SignalAccordionItem]
}
