import Foundation
import SwiftData

enum SubscriptionStatus: String, Codable {
    case trial, free, premium, lifetime
}

@Model
final class AppState {
    var hasCompletedOnboarding: Bool
    var notificationsEnabled: Bool
    var activeChildId: UUID?
    var graceDaysRemaining: Int
    var trialStartDate: Date?
    var subscriptionStatusRaw: String
    var hasSeenPaywall: Bool

    init(
        hasCompletedOnboarding: Bool = false,
        notificationsEnabled: Bool = false,
        activeChildId: UUID? = nil,
        graceDaysRemaining: Int = 0,
        trialStartDate: Date? = nil,
        subscriptionStatus: SubscriptionStatus = .trial,
        hasSeenPaywall: Bool = false
    ) {
        self.hasCompletedOnboarding = hasCompletedOnboarding
        self.notificationsEnabled = notificationsEnabled
        self.activeChildId = activeChildId
        self.graceDaysRemaining = graceDaysRemaining
        self.trialStartDate = trialStartDate
        self.subscriptionStatusRaw = subscriptionStatus.rawValue
        self.hasSeenPaywall = hasSeenPaywall
    }

    var subscriptionStatus: SubscriptionStatus {
        get { SubscriptionStatus(rawValue: subscriptionStatusRaw) ?? .trial }
        set { subscriptionStatusRaw = newValue.rawValue }
    }

    var trialDaysRemaining: Int {
        guard let start = trialStartDate else { return 7 }
        let days = Calendar.current.dateComponents([.day], from: start, to: .now).day ?? 0
        return max(0, 7 - days)
    }

    var isTrialActive: Bool {
        subscriptionStatus == .trial && trialDaysRemaining > 0
    }

    var hasPremiumAccess: Bool {
        switch subscriptionStatus {
        case .premium, .lifetime: return true
        case .trial: return isTrialActive
        case .free: return false
        }
    }
}
