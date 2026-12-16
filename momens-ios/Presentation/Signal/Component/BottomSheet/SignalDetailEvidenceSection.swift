import SwiftUI

struct SignalDetailEvidenceSection: View {
    let evidence: [SignalDetailEvidenceUiModel]

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("근거")
                .momensFont(.bodyM12)
                .foregroundStyle(MomensColor.gray400)

            ForEach(evidence) { item in
                SignalAccordion(
                    type: item.source,
                    time: item.time,
                    items: item.items,
                    initiallyExpanded: item.id == evidence.first?.id
                )
            }
        }
    }
}
