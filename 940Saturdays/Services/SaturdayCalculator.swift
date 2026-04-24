import Foundation

enum SaturdayCalculator {
    static let totalSaturdays = 940

    static func saturdaysRemaining(birthday: Date, now: Date = .now) -> Int {
        let calendar = Calendar.current
        let start = calendar.startOfDay(for: birthday)
        let end = calendar.startOfDay(for: now)
        guard end >= start else { return totalSaturdays }

        let weeks = calendar.dateComponents([.weekOfYear], from: start, to: end).weekOfYear ?? 0
        return max(0, totalSaturdays - weeks)
    }

    static func ageString(birthday: Date, name: String, now: Date = .now) -> String {
        let calendar = Calendar.current
        let comps = calendar.dateComponents([.year, .month], from: birthday, to: now)
        let years = comps.year ?? 0
        let months = comps.month ?? 0

        if years == 0 {
            if months == 0 { return "\(name) was just born" }
            return "\(name) is \(months) month\(months == 1 ? "" : "s") old today"
        }
        if months == 0 {
            return "\(name) is \(years) year\(years == 1 ? "" : "s") old today"
        }
        return "\(name) is \(years) year\(years == 1 ? "" : "s"), \(months) month\(months == 1 ? "" : "s") old today"
    }

    static func progressFraction(birthday: Date, now: Date = .now) -> Double {
        let remaining = saturdaysRemaining(birthday: birthday, now: now)
        return 1.0 - (Double(remaining) / Double(totalSaturdays))
    }
}
