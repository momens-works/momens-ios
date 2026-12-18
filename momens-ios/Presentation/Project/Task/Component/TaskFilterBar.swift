import SwiftUI

struct TaskFilterBar: View {
    let filters: [TaskFilterUiModel]
    let onFilterTap: (TaskFilterKind) -> Void

    var body: some View {
        HStack(spacing: 16) {
            Text("필터")
                .momensFont(.bodyM12)
                .foregroundStyle(MomensColor.gray800)
                .fixedSize()

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(filters, id: \.kind) { filter in
                        TaskFilterChip(filter: filter) {
                            onFilterTap(filter.kind)
                        }
                    }
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .overlay(alignment: .bottom) {
            MomensColor.gray200.frame(height: 1)
        }
    }
}

private struct TaskFilterChip: View {
    let filter: TaskFilterUiModel
    let onTap: () -> Void

    private var foregroundColor: Color {
        filter.isSelected ? MomensColor.white : MomensColor.gray800
    }

    private var backgroundColor: Color {
        filter.isSelected ? MomensColor.primary50 : MomensColor.white
    }

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 2) {
                Text(filter.displayText)
                    .momensFont(.bodyM12)
                    .lineLimit(1)

                Image("ic_down")
                    .renderingMode(.template)
                    .resizable()
                    .frame(width: 18, height: 18)
                    .accessibilityHidden(true)
            }
            .foregroundStyle(foregroundColor)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(backgroundColor, in: RoundedRectangle(cornerRadius: 4))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(filter.kind.label), \(filter.displayText)")
        .accessibilityAddTraits(filter.isSelected ? .isSelected : [])
    }
}

#Preview("TaskFilterBar - 기본") {
    TaskFilterBar(filters: TaskFilterUiModel.unselected, onFilterTap: { _ in })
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
}
