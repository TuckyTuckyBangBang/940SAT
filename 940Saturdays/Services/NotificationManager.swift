import Foundation
import UserNotifications

enum NotificationManager {
    private static let beforeMomentId = "before_moment"
    private static let reflectionId = "reflection"
    private static let weeklyRecapId = "weekly_recap"

    static func requestAuthorization() async -> Bool {
        let center = UNUserNotificationCenter.current()
        do {
            return try await center.requestAuthorization(options: [.alert, .sound, .badge])
        } catch {
            return false
        }
    }

    static func authorizationStatus() async -> UNAuthorizationStatus {
        await UNUserNotificationCenter.current().notificationSettings().authorizationStatus
    }

    static func rescheduleAll(child: Child?, routine: RoutineSettings?) async {
        let center = UNUserNotificationCenter.current()
        center.removeAllPendingNotificationRequests()

        guard let child, let routine else { return }
        guard await authorizationStatus() == .authorized else { return }

        scheduleBeforeMoment(child: child, routine: routine)
        scheduleReflection(child: child, routine: routine)
        scheduleWeeklyRecap(child: child)
    }

    private static func scheduleBeforeMoment(child: Child, routine: RoutineSettings) {
        let totalMinutes = routine.homeTimeHour * 60 + routine.homeTimeMinute - 30
        let hour = max(0, totalMinutes / 60)
        let minute = max(0, totalMinutes % 60)
        let prompt = PromptLibrary.prompt(for: child.birthday)

        let content = UNMutableNotificationContent()
        content.title = "Dinner in 30"
        content.body = "Tonight: \(prompt)"
        content.sound = .default

        let trigger = UNCalendarNotificationTrigger(
            dateMatching: DateComponents(hour: hour, minute: minute),
            repeats: true
        )
        let request = UNNotificationRequest(identifier: beforeMomentId, content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request)
    }

    private static func scheduleReflection(child: Child, routine: RoutineSettings) {
        let totalMinutes = routine.bedtimeHour * 60 + routine.bedtimeMinute + 45
        let hour = (totalMinutes / 60) % 24
        let minute = totalMinutes % 60

        let content = UNMutableNotificationContent()
        content.title = "How was tonight with \(child.name)?"
        content.body = "The house is quiet. Take 10 seconds to capture the moment."
        content.sound = .default

        let trigger = UNCalendarNotificationTrigger(
            dateMatching: DateComponents(hour: hour, minute: minute),
            repeats: true
        )
        let request = UNNotificationRequest(identifier: reflectionId, content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request)
    }

    private static func scheduleWeeklyRecap(child: Child) {
        let content = UNMutableNotificationContent()
        content.title = "Your week with \(child.name)"
        content.body = "See your recap"
        content.sound = .default

        var comps = DateComponents()
        comps.weekday = 1
        comps.hour = 9
        comps.minute = 0

        let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: true)
        let request = UNNotificationRequest(identifier: weeklyRecapId, content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request)
    }
}
