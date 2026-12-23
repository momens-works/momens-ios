import SwiftUI

struct SignalDetailEvidenceSection: View {
    let evidence: [SignalDetailEvidenceUiModel]
    @Binding var expandedIDs: Set<String>?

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
                    initiallyExpanded: evidence.count < 3,
                    expanded: Binding(
                        get: { expandedIDs?.contains(item.id) ?? (evidence.count < 3) },
                        set: { isExpanded in
                            var ids = expandedIDs ?? (evidence.count < 3 ? Set(evidence.map(\.id)) : [])
                            if isExpanded {
                                ids.insert(item.id)
                            } else {
                                ids.remove(item.id)
                            }
                            expandedIDs = ids
                        }
                    )
                )
            }
        }
    }
}
