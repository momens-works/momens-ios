import Foundation

extension Date {
    nonisolated func formattedMonthDay() -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ko_KR")
        formatter.dateFormat = "MM/dd"
        return formatter.string(from: self)
    }

    nonisolated func formattedKoreanDateWithWeekday() -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ko_KR")
        formatter.dateFormat = "yyyy.MM.dd(E)"
        return formatter.string(from: self)
    }
}
