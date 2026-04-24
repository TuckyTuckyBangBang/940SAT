import Foundation
import SwiftData

@Model
final class RoutineSettings {
    var wakeUpHour: Int
    var wakeUpMinute: Int
    var leaveHour: Int
    var leaveMinute: Int
    var homeTimeHour: Int
    var homeTimeMinute: Int
    var bedtimeHour: Int
    var bedtimeMinute: Int

    init(
        wakeUpHour: Int = 7,
        wakeUpMinute: Int = 0,
        leaveHour: Int = 8,
        leaveMinute: Int = 0,
        homeTimeHour: Int = 18,
        homeTimeMinute: Int = 0,
        bedtimeHour: Int = 20,
        bedtimeMinute: Int = 30
    ) {
        self.wakeUpHour = wakeUpHour
        self.wakeUpMinute = wakeUpMinute
        self.leaveHour = leaveHour
        self.leaveMinute = leaveMinute
        self.homeTimeHour = homeTimeHour
        self.homeTimeMinute = homeTimeMinute
        self.bedtimeHour = bedtimeHour
        self.bedtimeMinute = bedtimeMinute
    }

    var wakeUp: Date {
        get { Self.date(hour: wakeUpHour, minute: wakeUpMinute) }
        set {
            let comps = Calendar.current.dateComponents([.hour, .minute], from: newValue)
            wakeUpHour = comps.hour ?? 7
            wakeUpMinute = comps.minute ?? 0
        }
    }

    var leave: Date {
        get { Self.date(hour: leaveHour, minute: leaveMinute) }
        set {
            let comps = Calendar.current.dateComponents([.hour, .minute], from: newValue)
            leaveHour = comps.hour ?? 8
            leaveMinute = comps.minute ?? 0
        }
    }

    var homeTime: Date {
        get { Self.date(hour: homeTimeHour, minute: homeTimeMinute) }
        set {
            let comps = Calendar.current.dateComponents([.hour, .minute], from: newValue)
            homeTimeHour = comps.hour ?? 18
            homeTimeMinute = comps.minute ?? 0
        }
    }

    var bedtime: Date {
        get { Self.date(hour: bedtimeHour, minute: bedtimeMinute) }
        set {
            let comps = Calendar.current.dateComponents([.hour, .minute], from: newValue)
            bedtimeHour = comps.hour ?? 20
            bedtimeMinute = comps.minute ?? 30
        }
    }

    private static func date(hour: Int, minute: Int) -> Date {
        var comps = Calendar.current.dateComponents([.year, .month, .day], from: .now)
        comps.hour = hour
        comps.minute = minute
        return Calendar.current.date(from: comps) ?? .now
    }
}
