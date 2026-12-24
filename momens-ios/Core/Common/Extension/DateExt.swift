import Foundation

extension Date {
    nonisolated func formattedMonthDay() -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ko_KR")
        formatter.dateFormat = "M/d"
        return formatter.string(from: self)
    }

    nonisolated func formattedKoreanDateWithWeekday() -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ko_KR")
        formatter.dateFormat = "yyyy.MM.dd (EEEE)"
        return formatter.string(from: self)
    }
}
