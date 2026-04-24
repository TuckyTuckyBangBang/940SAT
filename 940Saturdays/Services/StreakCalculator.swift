import Foundation

enum StreakCalculator {
    static func currentStreak(reflections: [DailyReflection], graceDays: Int = 0, now: Date = .now) -> Int {
        guard !reflections.isEmpty else { return 0 }
        let calendar = Calendar.current
        let days = Set(reflections.map { calendar.startOfDay(for: $0.date) })

        var streak = 0
        var cursor = calendar.startOfDay(for: now)
        var graceUsed = 0

        if !days.contains(cursor) {
            cursor = calendar.date(byAdding: .day, value: -1, to: cursor) ?? cursor
        }

        while days.contains(cursor) {
            streak += 1
            cursor = calendar.date(byAdding: .day, value: -1, to: cursor) ?? cursor
            if !days.contains(cursor) && graceUsed < graceDays {
                graceUsed += 1
                streak += 1
                cursor = calendar.date(byAdding: .day, value: -1, to: cursor) ?? cursor
            }
        }

        return streak
    }

    static func daysPresentThisWeek(reflections: [DailyReflection], now: Date = .now) -> Int {
        let calendar = Calendar.current
        guard let weekInterval = calendar.dateInterval(of: .weekOfYear, for: now) else { return 0 }
        let days = Set(reflections
            .filter { $0.date >= weekInterval.start && $0.date < weekInterval.end }
            .map { calendar.startOfDay(for: $0.date) })
        return days.count
    }

    static func weekDayPresence(reflections: [DailyReflection], now: Date = .now) -> [Bool] {
        let calendar = Calendar.current
        let days = Set(reflections.map { calendar.startOfDay(for: $0.date) })
        let today = calendar.startOfDay(for: now)
        let weekdayIndex = calendar.component(.weekday, from: today) // 1=Sun..7=Sat
        let offsetToMonday = (weekdayIndex == 1) ? -6 : -(weekdayIndex - 2)
        guard let monday = calendar.date(byAdding: .day, value: offsetToMonday, to: today) else {
            return Array(repeating: false, count: 7)
        }
        return (0..<7).map { offset in
            guard let day = calendar.date(byAdding: .day, value: offset, to: monday) else {
                return false
            }
            return days.contains(calendar.startOfDay(for: day))
        }
    }
}
