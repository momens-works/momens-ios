import SwiftUI

struct TaskFilterBar: View {
    let filters: [TaskFilterUiModel]
    let onFilterTap: (TaskFilterKind) -> Void

    private var orderedFilters: [TaskFilterUiModel] {
        TaskFilterKind.allCases.compactMap { kind in
            filters.first { $0.kind == kind }
        }
    }

    var body: some View {
        HStack(spacing: 16) {
            Text("필터")
                .momensFont(.bodyM12)
                .foregroundStyle(MomensColor.gray800)
                .fixedSize()

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(orderedFilters, id: \.kind) { filter in
                        MomensButton(
                            text: filter.displayText,
                            action: { onFilterTap(filter.kind) },
                            isSelected: filter.isSelected,
                            type: filter.isSelected ? .primary : .white,
                            isDropdown: true
                        )
                    }
                }
            }
        }
    }
}

#Preview("TaskFilterBar - 기본") {
    TaskFilterBar(filters: TaskFilterUiModel.unselected, onFilterTap: { _ in })
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .overlay(alignment: .bottom) {
            MomensColor.gray200.frame(height: 1)
        }
        .background(MomensColor.uiBackground)
}

#Preview("TaskFilterBar - 선택") {
    TaskFilterBar(
        filters: [
            .assignee([
                TaskFilterAssigneeUiModel(id: "1", name: "강채원"),
                TaskFilterAssigneeUiModel(id: "2", name: "혜민")
            ]),
            .role(["Design", "iOS"]),
            .dueDate(.range(
                CalendarDay(year: 2026, month: 12, day: 19)...CalendarDay(year: 2026, month: 12, day: 25)
            )),
            .priority([.high])
        ],
        onFilterTap: { _ in }
    )
    .padding(.horizontal, 16)
    .padding(.vertical, 12)
    .overlay(alignment: .bottom) {
        MomensColor.gray200.frame(height: 1)
    }
    .background(MomensColor.uiBackground)
}
