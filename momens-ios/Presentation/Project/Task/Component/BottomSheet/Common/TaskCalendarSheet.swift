import SwiftUI

struct TaskCalendarSheet: View {
    let title: String
    let month: CalendarMonth
    let selectionMode: CalendarSelectionMode
    let selection: CalendarSelection
    let onMonthChange: (CalendarMonth) -> Void
    let onSelectionChange: (CalendarSelection) -> Void
    let onUnassigned: () -> Void
    let onApply: () -> Void
    var today = CalendarDay.today

    var body: some View {
        VStack(alignment: .leading, spacing: 32) {
            ViewThatFits(in: .vertical) {
                sheetContent

                ScrollView {
                    sheetContent
                }
                .scrollBounceBehavior(.basedOnSize)
                .scrollDismissesKeyboard(.interactively)
            }

            TaskBottomSheetActions(
                resetTitle: "미지정",
                onReset: onUnassigned,
                onApply: onApply
            )
            .padding(.horizontal, 4)
        }
    }

    private var sheetContent: some View {
        VStack(alignment: .leading, spacing: 20) {
            TaskBottomSheetHeader(title: title)

            MomensCalendar(
                month: month,
                selectionMode: selectionMode,
                selection: selection,
                onSelectionChange: onSelectionChange,
                onMonthChange: onMonthChange,
                today: today
            )
        }
    }
}

#Preview("TaskCalendarSheet") {
    TaskCalendarSheet(
        title: "마감일 선택",
        month: CalendarMonth(year: CalendarDay.today.year, month: CalendarDay.today.month),
        selectionMode: .single,
        selection: .empty,
        onMonthChange: { _ in },
        onSelectionChange: { _ in },
        onUnassigned: {},
        onApply: {}
    )
    .padding(16)
}
