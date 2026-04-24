import SwiftUI
import SwiftData

private enum OnboardingStep: Equatable {
    case welcome
    case personalize
    case firstWin(name: String, birthday: Date)
    case paywall(name: String, birthday: Date, saturdays: Int)
}

private struct PendingRoutine: Equatable {
    var wakeUp: Date
    var leave: Date
    var homeTime: Date
    var bedtime: Date
}

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.scenePhase) private var scenePhase
    @Query private var appStates: [AppState]
    @Query private var children: [Child]
    @Query private var routines: [RoutineSettings]

    @State private var onboardingStep: OnboardingStep = .welcome
    @State private var pendingChildren: [OnboardingChild] = []
    @State private var pendingRoutine: PendingRoutine?
    @State private var overrideFamilyMoment: Bool = false

    private var appState: AppState {
        if let existing = appStates.first { return existing }
        let new = AppState()
        modelContext.insert(new)
        try? modelContext.save()
        return new
    }

    private var activeChild: Child? {
        if let id = appState.activeChildId, let c = children.first(where: { $0.id == id }) { return c }
        return children.first
    }

    private var phase: TimePhase {
        TimePhaseCalculator.currentPhase(routine: routines.first)
    }

    var body: some View {
        Group {
            if appState.hasCompletedOnboarding {
                if phase.isFamilyMoment && !overrideFamilyMoment, let child = activeChild {
                    DuringMomentView(childName: child.name) {
                        overrideFamilyMoment = true
                    }
                } else {
                    HomeView()
                }
            } else {
                onboardingFlow
            }
        }
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .active { overrideFamilyMoment = false }
        }
    }

    @ViewBuilder
    private var onboardingFlow: some View {
        switch onboardingStep {
        case .welcome:
            WelcomeView {
                withAnimation { onboardingStep = .personalize }
            }
        case .personalize:
            PersonalizeView { kids in
                pendingChildren = kids
                guard let first = kids.first else { return }
                withAnimation {
                    onboardingStep = .firstWin(name: first.name, birthday: first.birthday)
                }
            }
        case let .firstWin(name, birthday):
            FirstWinView(childName: name, childBirthday: birthday) { wakeUp, leave, homeTime, bedtime in
                pendingRoutine = PendingRoutine(wakeUp: wakeUp, leave: leave, homeTime: homeTime, bedtime: bedtime)
                let saturdays = SaturdayCalculator.saturdaysRemaining(birthday: birthday)
                withAnimation {
                    onboardingStep = .paywall(name: name, birthday: birthday, saturdays: saturdays)
                }
            }
        case let .paywall(name, _, saturdays):
            PaywallView(
                childName: name,
                saturdaysRemaining: saturdays,
                trialDaysRemaining: 7,
                isInOnboarding: true,
                onStartTrial: {
                    startTrialIfNeeded()
                },
                onPurchaseComplete: { plan in
                    applyPurchase(plan)
                    completeOnboardingWithPending()
                },
                onSkip: {
                    completeOnboardingWithPending()
                }
            )
            .onAppear { appState.hasSeenPaywall = true; try? modelContext.save() }
        }
    }

    private func completeOnboardingWithPending() {
        guard let r = pendingRoutine else { return }
        completeOnboarding(wakeUp: r.wakeUp, leave: r.leave, homeTime: r.homeTime, bedtime: r.bedtime)
    }

    private func startTrialIfNeeded() {
        if appState.trialStartDate == nil {
            appState.trialStartDate = .now
            appState.subscriptionStatus = .trial
            try? modelContext.save()
        }
    }

    private func applyPurchase(_ plan: SubscriptionPlan) {
        switch plan {
        case .lifetime:
            appState.subscriptionStatus = .lifetime
        case .monthly, .annual:
            appState.subscriptionStatus = .premium
        }
        try? modelContext.save()
    }

    private func completeOnboarding(wakeUp: Date, leave: Date, homeTime: Date, bedtime: Date) {
        for kid in pendingChildren where !kid.name.trimmingCharacters(in: .whitespaces).isEmpty {
            let child = Child(name: kid.name, birthday: kid.birthday)
            modelContext.insert(child)
            if appState.activeChildId == nil {
                appState.activeChildId = child.id
            }
        }

        let cal = Calendar.current
        let wakeComps = cal.dateComponents([.hour, .minute], from: wakeUp)
        let leaveComps = cal.dateComponents([.hour, .minute], from: leave)
        let homeComps = cal.dateComponents([.hour, .minute], from: homeTime)
        let bedComps = cal.dateComponents([.hour, .minute], from: bedtime)
        let routine = routines.first ?? {
            let r = RoutineSettings()
            modelContext.insert(r)
            return r
        }()
        routine.wakeUpHour = wakeComps.hour ?? 7
        routine.wakeUpMinute = wakeComps.minute ?? 0
        routine.leaveHour = leaveComps.hour ?? 8
        routine.leaveMinute = leaveComps.minute ?? 0
        routine.homeTimeHour = homeComps.hour ?? 18
        routine.homeTimeMinute = homeComps.minute ?? 0
        routine.bedtimeHour = bedComps.hour ?? 20
        routine.bedtimeMinute = bedComps.minute ?? 30

        if appState.trialStartDate == nil {
            appState.trialStartDate = .now
            appState.subscriptionStatus = .trial
        }

        appState.hasCompletedOnboarding = true
        try? modelContext.save()

        Task {
            let granted = await NotificationManager.requestAuthorization()
            appState.notificationsEnabled = granted
            try? modelContext.save()
            let child = children.first { $0.id == appState.activeChildId } ?? children.first
            await NotificationManager.rescheduleAll(child: child, routine: routine)
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [Child.self, DailyReflection.self, RoutineSettings.self, AppState.self], inMemory: true)
}
