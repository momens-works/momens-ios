enum TaskCreateDueDate: Equatable {
    case notSelected
    case unassigned
    case selected(CalendarDay)

    var displayText: String {
        switch self {
        case .notSelected:
            return "마감일 선택"
        case .unassigned:
            return "미지정"
        case .selected(let day):
            return day.toDueDateText() ?? "마감일 선택"
        }
    }

    var selectedDay: CalendarDay? {
        switch self {
        case .notSelected, .unassigned:
            nil
        case .selected(let day):
            day
        }
    }

    func initialCalendarSelection(today: CalendarDay = .today) -> CalendarSelection {
        .single(selectedDay ?? today)
    }
}
