import SwiftUI
import SwiftData

private enum DailyFlowStep {
    case reflection
    case photo
    case celebration
}

struct DailyFlowCoordinator: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \DailyReflection.date, order: .reverse) private var allReflections: [DailyReflection]
    @Query private var appStates: [AppState]

    let child: Child

    @State private var step: DailyFlowStep = .reflection
    @State private var rating: Int = 0
    @State private var memory: String = ""
    @State private var photoData: Data?
    @State private var showPaywall: Bool = false

    @State private var savedStreak: Int = 0

    private var appState: AppState? { appStates.first }
    private var childReflections: [DailyReflection] { allReflections.filter { $0.childId == child.id } }
    private var hasPremium: Bool { appState?.hasPremiumAccess ?? false }

    var body: some View {
        Group {
            switch step {
            case .reflection:
                ReflectionView(
                    child: child,
                    rating: $rating,
                    memory: $memory,
                    hasPremium: hasPremium,
                    onUpgradeTap: { showPaywall = true },
                    onNext: {
                        if hasPremium {
                            withAnimation { step = .photo }
                        } else {
                            saveAndFinish()
                        }
                    },
                    onSkip: { saveAndFinish() }
                )
            case .photo:
                PhotoJournalView(
                    memory: memory,
                    photoData: $photoData,
                    onSave: { saveAndFinish() },
                    onSkip: { saveAndFinish() }
                )
            case .celebration:
                CelebrationView(
                    child: child,
                    streak: savedStreak,
                    memoriesCount: childReflections.filter { $0.memory != nil }.count,
                    saturdaysRemaining: SaturdayCalculator.saturdaysRemaining(birthday: child.birthday),
                    daysPresentThisWeek: StreakCalculator.daysPresentThisWeek(reflections: childReflections),
                    weekPresence: StreakCalculator.weekDayPresence(reflections: childReflections),
                    onDone: { dismiss() }
                )
            }
        }
        .sheet(isPresented: $showPaywall) {
            PaywallView(
                childName: child.name,
                saturdaysRemaining: SaturdayCalculator.saturdaysRemaining(birthday: child.birthday),
                trialDaysRemaining: appState?.trialDaysRemaining ?? 0,
                isInOnboarding: false,
                onStartTrial: {},
                onPurchaseComplete: { plan in
                    if let state = appState {
                        state.subscriptionStatus = (plan == .lifetime) ? .lifetime : .premium
                        try? modelContext.save()
                    }
                    showPaywall = false
                },
                onSkip: { showPaywall = false }
            )
        }
    }

    private func saveAndFinish() {
        let today = Calendar.current.startOfDay(for: .now)
        let existing = childReflections.first { Calendar.current.startOfDay(for: $0.date) == today }

        if let existing {
            existing.presenceRating = rating
            existing.memory = memory.isEmpty ? nil : memory
            if let photoData { existing.photoData = photoData }
            existing.conversationPromptUsed = PromptLibrary.prompt(for: child.birthday)
        } else {
            let r = DailyReflection(
                childId: child.id,
                date: .now,
                presenceRating: rating,
                memory: memory.isEmpty ? nil : memory,
                photoData: photoData,
                conversationPromptUsed: PromptLibrary.prompt(for: child.birthday)
            )
            modelContext.insert(r)
        }

        try? modelContext.save()

        let newStreak = StreakCalculator.currentStreak(
            reflections: childReflections,
            graceDays: appState?.graceDaysRemaining ?? 0
        )
        savedStreak = newStreak

        if newStreak > 0, newStreak % 7 == 0, let state = appState {
            state.graceDaysRemaining += 1
            try? modelContext.save()
        }

        withAnimation { step = .celebration }
    }
}
