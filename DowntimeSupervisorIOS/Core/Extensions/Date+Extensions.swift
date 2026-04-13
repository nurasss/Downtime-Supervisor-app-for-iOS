import Foundation

extension Date {
    var shortFormatted: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ru_RU")
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter.string(from: self)
    }

    var mediumFormatted: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ru_RU")
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: self)
    }
}

extension Double {
    var hoursFormatted: String {
        String(format: "%.1f ч", self)
    }

    var currencyFormatted: String {
        let f = NumberFormatter()
        f.locale = Locale(identifier: "ru_RU")
        f.numberStyle = .currency
        f.currencyCode = "RUB"
        return f.string(from: NSNumber(value: self)) ?? "₽\(self)"
    }

    var percentFormatted: String {
        String(format: "%.1f%%", self * 100)
    }
}
