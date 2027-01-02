import SwiftUI

struct TaskDueDateFilterSheet: View {
    let month: CalendarMonth
    let selection: CalendarSelection
    let onMonthChange: (CalendarMonth) -> Void
    let onSelectionChange: (CalendarSelection) -> Void
    let onUnassigned: () -> Void
    let onApply: () -> Void
    var today = CalendarDay.today

    var body: some View {
        TaskCalendarSheet(
            title: "마감일 필터",
            month: month,
            selectionMode: .range,
            selection: selection,
            onMonthChange: onMonthChange,
            onSelectionChange: onSelectionChange,
            onUnassigned: onUnassigned,
            onApply: onApply,
            today: today
        )
    }
}

#Preview("TaskDueDateFilterSheet") {
    TaskDueDateFilterSheet(
        month: CalendarMonth(year: CalendarDay.today.year, month: CalendarDay.today.month),
        selection: .empty,
        onMonthChange: { _ in },
        onSelectionChange: { _ in },
        onUnassigned: {},
        onApply: {}
    )
    .padding(16)
}
