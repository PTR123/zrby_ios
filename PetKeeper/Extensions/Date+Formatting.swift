import Foundation

extension Date {
    var formattedDate: String {
        formatted(date: .abbreviated, time: .omitted)
    }

    var iso8601String: String {
        ISO8601DateFormatter().string(from: self)
    }

    func ageString() -> String {
        let components = Calendar.current.dateComponents([.year, .month], from: self, to: Date())
        if let years = components.year, years > 0 {
            return "\(years)岁\(components.month ?? 0)个月"
        }
        return "\(components.month ?? 0)个月"
    }
}

extension String {
    var parsedDate: Date? {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        if let date = formatter.date(from: self) { return date }
        formatter.formatOptions = [.withInternetDateTime]
        return formatter.date(from: self)
    }
}
