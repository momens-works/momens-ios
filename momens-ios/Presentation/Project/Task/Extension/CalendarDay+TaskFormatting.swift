import Foundation

extension CalendarDay {
    func toFilterText() -> String {
        "\(month)/\(day)"
    }

    func toDueDateText() -> String? {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .current
        guard let date = calendar.date(from: DateComponents(year: year, month: month, day: day)) else {
            return nil
        }
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ko_KR")
        formatter.calendar = calendar
        formatter.timeZone = calendar.timeZone
        formatter.dateFormat = "yyyy.MM.dd (E)"
        return formatter.string(from: date)
    }
}
