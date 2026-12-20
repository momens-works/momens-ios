extension String {
    func withAdditionalCount(_ selectedCount: Int) -> String {
        selectedCount > 1 ? "\(self) +\(selectedCount - 1)" : self
    }
}

extension CalendarDay {
    func toFilterText() -> String {
        "\(month)/\(day)"
    }
}
