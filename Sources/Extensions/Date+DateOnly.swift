import Foundation

extension Date {
    func dateOnlyComponents(calendar: Calendar) -> DateComponents {
        let parts = calendar.dateComponents([.year, .month, .day], from: self)
        return DateComponents(year: parts.year, month: parts.month, day: parts.day)
    }

    func dateOnly(calendar: Calendar) -> Date {
        dateOnlyComponents(calendar: calendar).date(in: calendar)
    }
}

extension DateComponents {
    func date(in calendar: Calendar) -> Date {
        calendar.date(from: self)!
    }
}
