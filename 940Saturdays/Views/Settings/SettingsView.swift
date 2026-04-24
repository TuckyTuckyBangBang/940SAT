import SwiftUI
import SwiftData
import UserNotifications

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @Query private var children: [Child]
    @Query private var appStates: [AppState]
    @Query private var routines: [RoutineSettings]
    @Query private var reflections: [DailyReflection]

    @State private var manager = SubscriptionManager.shared
    @State private var notificationsAuthorized: Bool = false
    @State private var editingChild: Child?
    @State private var showAddChild: Bool = false
    @State private var showResetConfirm: Bool = false
    @State private var showPaywall: Bool = false

    private var appState: AppState? { appStates.first }
    private var routine: RoutineSettings? { routines.first }

    private var appVersion: String {
        let v = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "–"
        let b = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "–"
        return "\(v) (\(b))"
    }

    var body: some View {
        NavigationStack {
            List {
                subscriptionSection
                childrenSection
                routineSection
                notificationsSection
                legalSection
                dangerZoneSection
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .sheet(item: $editingChild) { child in
            EditChildView(child: child)
        }
        .sheet(isPresented: $showAddChild) {
            AddChildView()
        }
        .sheet(isPresented: $showPaywall) {
            if let activeChild = children.first {
                PaywallView(
                    childName: activeChild.name,
                    saturdaysRemaining: SaturdayCalculator.saturdaysRemaining(birthday: activeChild.birthday),
                    trialDaysRemaining: appState?.trialDaysRemaining ?? 0,
                    isInOnboarding: false,
                    onStartTrial: {},
                    onPurchaseComplete: { plan in
                        appState?.subscriptionStatus = (plan == .lifetime) ? .lifetime : .premium
                        try? modelContext.save()
                        showPaywall = false
                    },
                    onSkip: { showPaywall = false }
                )
            }
        }
        .confirmationDialog(
            "Reset all data?",
            isPresented: $showResetConfirm,
            titleVisibility: .visible
        ) {
            Button("Reset everything", role: .destructive) {
                resetAllData()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This deletes your children, reflections, photos, and streak. It can't be undone.")
        }
        .task {
            await refreshNotificationStatus()
            await manager.loadProducts()
            await manager.refreshEntitlements()
        }
    }

    // MARK: - Subscription

    private var subscriptionSection: some View {
        Section {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Current plan")
                        .font(.body)
                    Text(planDescription)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                if appState?.hasPremiumAccess == true {
                    Text("Active")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(BrandColors.emerald)
                }
            }

            if appState?.subscriptionStatus == .trial || appState?.subscriptionStatus == .free {
                Button {
                    HapticFeedback.selection()
                    showPaywall = true
                } label: {
                    HStack {
                        Image(systemName: "sparkles")
                        Text("Upgrade to Premium")
                    }
                    .foregroundStyle(BrandColors.indigo)
                }
            }

            if let plan = manager.entitledPlan, plan != .lifetime {
                Link(destination: AppLinks.manageSubscription) {
                    HStack {
                        Text("Manage subscription")
                        Spacer()
                        Image(systemName: "arrow.up.right.square")
                            .foregroundStyle(.secondary)
                    }
                }
            }

            Button {
                Task { await manager.restorePurchases() }
            } label: {
                Text("Restore purchases")
            }
        } header: {
            Text("Subscription")
        }
    }

    private var planDescription: String {
        guard let state = appState else { return "—" }
        switch state.subscriptionStatus {
        case .lifetime: return "Lifetime access"
        case .premium: return "Premium"
        case .trial:
            let d = state.trialDaysRemaining
            if d > 0 { return "Free trial · \(d) day\(d == 1 ? "" : "s") left" }
            return "Trial ended"
        case .free: return "Free"
        }
    }

    // MARK: - Children

    private var childrenSection: some View {
        Section {
            ForEach(children) { child in
                Button {
                    editingChild = child
                } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(child.name)
                                .foregroundStyle(.primary)
                            Text(SaturdayCalculator.ageString(birthday: child.birthday, name: "").replacingOccurrences(of: " is ", with: ""))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        Text("\(SaturdayCalculator.saturdaysRemaining(birthday: child.birthday)) Saturdays")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Image(systemName: "chevron.right")
                            .font(.caption)
                            .foregroundStyle(.tertiary)
                    }
                }
            }

            if appState?.hasPremiumAccess == true || children.isEmpty {
                Button {
                    showAddChild = true
                } label: {
                    HStack {
                        Image(systemName: "plus.circle.fill")
                            .foregroundStyle(BrandColors.indigo)
                        Text("Add another child")
                            .foregroundStyle(BrandColors.indigo)
                    }
                }
            } else {
                Button {
                    showPaywall = true
                } label: {
                    HStack {
                        Image(systemName: "lock.fill")
                            .foregroundStyle(.secondary)
                        Text("Add another child")
                            .foregroundStyle(.secondary)
                        Spacer()
                        Text("Premium")
                            .font(.caption.weight(.heavy))
                            .foregroundStyle(BrandColors.darkBackground)
                            .padding(.horizontal, 8).padding(.vertical, 3)
                            .background(BrandColors.amberBright, in: Capsule())
                    }
                }
            }
        } header: {
            Text("Children")
        }
    }

    // MARK: - Routine

    @ViewBuilder
    private var routineSection: some View {
        if let routine {
            Section {
                timeRow(icon: "sun.max.fill", tint: BrandColors.amber, label: "Wake up", hour: routine.wakeUpHour, minute: routine.wakeUpMinute) { h, m in
                    routine.wakeUpHour = h; routine.wakeUpMinute = m
                }
                timeRow(icon: "backpack.fill", tint: BrandColors.amber, label: "Leave", hour: routine.leaveHour, minute: routine.leaveMinute) { h, m in
                    routine.leaveHour = h; routine.leaveMinute = m
                }
                timeRow(icon: "house.fill", tint: BrandColors.indigo, label: "Home", hour: routine.homeTimeHour, minute: routine.homeTimeMinute) { h, m in
                    routine.homeTimeHour = h; routine.homeTimeMinute = m
                }
                timeRow(icon: "moon.fill", tint: BrandColors.indigo, label: "Bedtime", hour: routine.bedtimeHour, minute: routine.bedtimeMinute) { h, m in
                    routine.bedtimeHour = h; routine.bedtimeMinute = m
                }
            } header: {
                Text("Daily routine")
            } footer: {
                Text("Notifications fire 30 minutes before home and 45 minutes after bedtime. No notifications during family time.")
                    .font(.caption)
            }
        }
    }

    private func timeRow(icon: String, tint: Color, label: String, hour: Int, minute: Int, onChange: @escaping (Int, Int) -> Void) -> some View {
        let binding = Binding<Date>(
            get: {
                var comps = Calendar.current.dateComponents([.year, .month, .day], from: .now)
                comps.hour = hour
                comps.minute = minute
                return Calendar.current.date(from: comps) ?? .now
            },
            set: { newDate in
                let comps = Calendar.current.dateComponents([.hour, .minute], from: newDate)
                onChange(comps.hour ?? hour, comps.minute ?? minute)
                try? modelContext.save()
                rescheduleNotifications()
            }
        )

        return HStack {
            Image(systemName: icon)
                .foregroundStyle(tint)
                .frame(width: 22)
            Text(label)
            Spacer()
            DatePicker("", selection: binding, displayedComponents: .hourAndMinute)
                .labelsHidden()
        }
    }

    // MARK: - Notifications

    private var notificationsSection: some View {
        Section {
            HStack {
                Image(systemName: notificationsAuthorized ? "bell.fill" : "bell.slash.fill")
                    .foregroundStyle(notificationsAuthorized ? BrandColors.emerald : .secondary)
                    .frame(width: 22)
                Text("Notifications")
                Spacer()
                Text(notificationsAuthorized ? "On" : "Off")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
            }

            if !notificationsAuthorized {
                Link(destination: AppLinks.iosSettings) {
                    HStack {
                        Text("Enable in Settings")
                        Spacer()
                        Image(systemName: "arrow.up.right.square")
                            .foregroundStyle(.secondary)
                    }
                }
            }
        } header: {
            Text("Notifications")
        }
    }

    // MARK: - Legal

    private var legalSection: some View {
        Section {
            Link(destination: AppLinks.privacyPolicy) {
                HStack { Text("Privacy Policy"); Spacer(); Image(systemName: "arrow.up.right.square").foregroundStyle(.secondary) }
            }
            Link(destination: AppLinks.termsOfService) {
                HStack { Text("Terms of Service"); Spacer(); Image(systemName: "arrow.up.right.square").foregroundStyle(.secondary) }
            }
            Link(destination: AppLinks.support) {
                HStack { Text("Contact support"); Spacer(); Image(systemName: "arrow.up.right.square").foregroundStyle(.secondary) }
            }
            HStack {
                Text("Version")
                Spacer()
                Text(appVersion)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        } header: {
            Text("About")
        }
    }

    // MARK: - Danger zone

    private var dangerZoneSection: some View {
        Section {
            Button(role: .destructive) {
                showResetConfirm = true
            } label: {
                HStack {
                    Image(systemName: "trash.fill")
                    Text("Reset all data")
                }
            }
        } footer: {
            Text("Removes all children, reflections, and photos from this device.")
                .font(.caption)
        }
    }

    // MARK: - Actions

    private func refreshNotificationStatus() async {
        let status = await NotificationManager.authorizationStatus()
        await MainActor.run {
            notificationsAuthorized = (status == .authorized)
        }
    }

    private func rescheduleNotifications() {
        guard let routine else { return }
        let active = children.first { $0.id == appState?.activeChildId } ?? children.first
        Task {
            await NotificationManager.rescheduleAll(child: active, routine: routine)
        }
    }

    private func resetAllData() {
        for r in reflections { modelContext.delete(r) }
        for c in children { modelContext.delete(c) }
        for rt in routines { modelContext.delete(rt) }
        if let state = appState {
            state.hasCompletedOnboarding = false
            state.activeChildId = nil
            state.graceDaysRemaining = 0
            state.trialStartDate = nil
            state.subscriptionStatus = .trial
            state.hasSeenPaywall = false
        }
        try? modelContext.save()
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        dismiss()
    }
}
