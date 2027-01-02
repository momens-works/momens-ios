import SwiftUI

struct TaskCreateDueDateSheet: View {
    let month: CalendarMonth
    let selectedDay: CalendarDay?
    let onMonthChange: (CalendarMonth) -> Void
    let onDayChange: (CalendarDay?) -> Void
    let onUnassigned: () -> Void
    let onApply: () -> Void
    var today = CalendarDay.today

    var body: some View {
        TaskCalendarSheet(
            title: "마감일 선택",
            month: month,
            selectionMode: .single,
            selection: selectedDay.map(CalendarSelection.single) ?? .empty,
            onMonthChange: onMonthChange,
            onSelectionChange: { selection in
                if case .single(let day) = selection {
                    onDayChange(day)
                } else {
                    onDayChange(nil)
                }
            },
            onUnassigned: onUnassigned,
            onApply: onApply,
            today: today
        )
    }
}

#Preview("TaskCreateDueDateSheet") {
    TaskCreateDueDateSheet(
        month: CalendarMonth(year: CalendarDay.today.year, month: CalendarDay.today.month),
        selectedDay: nil,
        onMonthChange: { _ in },
        onDayChange: { _ in },
        onUnassigned: {},
        onApply: {}
    )
    .padding(16)
}
