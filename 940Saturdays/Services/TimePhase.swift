import Foundation

enum TimePhase: Equatable {
    case morning
    case preMoment(minutesUntilHome: Int)
    case familyMoment
    case postBedtime
    case lateNight

    var isFamilyMoment: Bool {
        if case .familyMoment = self { return true }
        return false
    }
}

enum TimePhaseCalculator {
    static func currentPhase(routine: RoutineSettings?, now: Date = .now) -> TimePhase {
        guard let routine else { return .morning }
        let calendar = Calendar.current
        let nowComps = calendar.dateComponents([.hour, .minute], from: now)
        let nowMinutes = (nowComps.hour ?? 0) * 60 + (nowComps.minute ?? 0)

        let home = routine.homeTimeHour * 60 + routine.homeTimeMinute
        let bed = routine.bedtimeHour * 60 + routine.bedtimeMinute

        if nowMinutes >= home && nowMinutes < bed {
            return .familyMoment
        }

        let minutesUntilHome = home - nowMinutes
        if minutesUntilHome > 0 && minutesUntilHome <= 120 {
            return .preMoment(minutesUntilHome: minutesUntilHome)
        }

        let reflectionWindowMinutes = 45
        if nowMinutes >= bed + reflectionWindowMinutes - 15 && nowMinutes < bed + 240 {
            return .postBedtime
        }

        if nowMinutes >= bed + 240 || nowMinutes < 5 * 60 {
            return .lateNight
        }

        return .morning
    }

    static func hasReflectedToday(reflections: [DailyReflection], childId: UUID, now: Date = .now) -> Bool {
        let startOfDay = Calendar.current.startOfDay(for: now)
        return reflections.contains { r in
            r.childId == childId && Calendar.current.startOfDay(for: r.date) == startOfDay
        }
    }
}
