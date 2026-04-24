import SwiftUI
import SwiftData

struct HomeView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var children: [Child]
    @Query(sort: \DailyReflection.date, order: .reverse) private var reflections: [DailyReflection]
    @Query private var appStates: [AppState]
    @Query private var routines: [RoutineSettings]

    @State private var activeSheet: ActiveSheet?
    @State private var dismissedBannerDay: Int = -1
    @State private var subscriptionManager = SubscriptionManager.shared

    enum ActiveSheet: Identifiable {
        case before
        case reflection
        case paywall
        case weeklyRecap
        case monthlyCapsule
        case settings
        var id: Int { hashValue }
    }

    private var appState: AppState? { appStates.first }
    private var routine: RoutineSettings? { routines.first }
    private var currentPhase: TimePhase { TimePhaseCalculator.currentPhase(routine: routine) }

    private var activeChild: Child? {
        if let id = appState?.activeChildId, let c = children.first(where: { $0.id == id }) { return c }
        return children.first
    }

    private var childReflections: [DailyReflection] {
        guard let id = activeChild?.id else { return [] }
        return reflections.filter { $0.childId == id }
    }

    var body: some View {
        ZStack {
            BrandColors.lightBackground.ignoresSafeArea()

            if let child = activeChild {
                ScrollView {
                    VStack(spacing: 20) {
                        header(child: child)

                        if children.count > 1 {
                            childSwitcher
                        }

                        if let banner = trialBanner(for: child) {
                            banner
                        }

                        streakCard
                        contextCard(child: child)
                        lifetimeJourney(child: child)
                        memoriesSection
                        weekDots
                    }
                    .padding(20)
                    .padding(.bottom, 40)
                }
            } else {
                emptyState
            }
        }
        .sheet(item: $activeSheet) { sheet in
            sheetContent(for: sheet)
        }
        .task {
            await subscriptionManager.loadProducts()
        }
    }

    @ViewBuilder
    private func trialBanner(for child: Child) -> (some View)? {
        if let state = appState,
           state.isTrialActive,
           dismissedBannerDay != state.trialDaysRemaining {
            PaywallBanner(
                trialDaysRemaining: state.trialDaysRemaining,
                introWeeklyPrice: subscriptionManager.standardWeeklyPrice(for: .annual),
                onTap: { activeSheet = .paywall },
                onDismiss: { dismissedBannerDay = state.trialDaysRemaining }
            )
        } else {
            EmptyView()
        }
    }

    @ViewBuilder
    private func sheetContent(for sheet: ActiveSheet) -> some View {
        if let child = activeChild, let routine {
            switch sheet {
            case .before:
                BeforeMomentView(child: child, routine: routine) {
                    activeSheet = nil
                }
            case .reflection:
                DailyFlowCoordinator(child: child)
            case .paywall:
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
                        activeSheet = nil
                    },
                    onSkip: { activeSheet = nil }
                )
            case .weeklyRecap:
                WeeklyRecapView(child: child)
            case .monthlyCapsule:
                MonthlyCapsuleView(child: child)
            case .settings:
                SettingsView()
            }
        }
    }

    private func openRecap(_ sheet: ActiveSheet) {
        if appState?.hasPremiumAccess == true {
            activeSheet = sheet
        } else {
            activeSheet = .paywall
        }
    }

    private func header(child: Child) -> some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 4) {
                Text(greeting)
                    .font(BrandTypography.body(14))
                    .foregroundStyle(.black.opacity(0.5))
                Text("with \(child.name)")
                    .font(BrandTypography.headline(28, weight: .bold))
                    .tracking(-0.5)
                    .foregroundStyle(.black)
            }

            Spacer()

            HStack(spacing: 10) {
                HStack(spacing: 6) {
                    Image(systemName: "calendar")
                        .font(.system(size: 11, weight: .semibold))
                    Text("\(SaturdayCalculator.saturdaysRemaining(birthday: child.birthday))")
                        .font(BrandTypography.body(13, weight: .bold))
                }
                .foregroundStyle(.white)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(BrandGradients.primary, in: Capsule())

                Button {
                    activeSheet = .settings
                } label: {
                    Image(systemName: "gearshape.fill")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(.black.opacity(0.5))
                        .frame(width: 36, height: 36)
                        .background(BrandColors.lightCard, in: Circle())
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var childSwitcher: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(children) { child in
                    Button {
                        setActive(child)
                    } label: {
                        Text(child.name)
                            .font(BrandTypography.body(13, weight: .semibold))
                            .foregroundStyle(isActive(child) ? .white : .black.opacity(0.6))
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(
                                isActive(child)
                                    ? AnyShapeStyle(BrandGradients.primary)
                                    : AnyShapeStyle(BrandColors.lightCard),
                                in: Capsule()
                            )
                    }
                }
            }
        }
    }

    private var streakCard: some View {
        let streak = StreakCalculator.currentStreak(
            reflections: childReflections,
            graceDays: appState?.graceDaysRemaining ?? 0
        )
        let daysThisWeek = StreakCalculator.daysPresentThisWeek(reflections: childReflections)

        let graceDays = appState?.graceDaysRemaining ?? 0

        return VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("PRESENCE STREAK")
                    .sectionLabel()
                    .foregroundStyle(.white.opacity(0.8))
                Spacer()
                if graceDays > 0 {
                    HStack(spacing: 4) {
                        Image(systemName: "heart.fill")
                            .font(.system(size: 10))
                        Text("\(graceDays) grace")
                            .font(BrandTypography.body(11, weight: .semibold))
                    }
                    .foregroundStyle(.white.opacity(0.85))
                }
            }

            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text("\(streak)")
                    .font(BrandTypography.display(40, weight: .heavy))
                Text(streak == 1 ? "day" : "days")
                    .font(BrandTypography.body(16, weight: .medium))
                    .foregroundStyle(.white.opacity(0.9))
            }
            .foregroundStyle(.white)

            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("THIS WEEK")
                        .font(BrandTypography.body(10, weight: .bold))
                        .tracking(1)
                    Spacer()
                    Text("\(daysThisWeek) of 7 days")
                        .font(BrandTypography.body(11, weight: .semibold))
                }
                .foregroundStyle(.white.opacity(0.8))

                InlineProgressBar(
                    fraction: Double(daysThisWeek) / 7.0,
                    height: 6,
                    trackStyle: AnyShapeStyle(Color.white.opacity(0.2)),
                    fillStyle: AnyShapeStyle(Color.white)
                )
            }
        }
        .padding(20)
        .background(BrandGradients.warmth, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .shadow(color: BrandColors.orange.opacity(0.25), radius: 16, y: 6)
    }

    @ViewBuilder
    private func contextCard(child: Child) -> some View {
        let alreadyReflected = TimePhaseCalculator.hasReflectedToday(reflections: reflections, childId: child.id)
        let isInfantToddler = AgeBand.forAge(birthday: child.birthday) == .infantToddler
        let promptLabel = isInfantToddler
            ? "TONIGHT WITH \(child.name.uppercased())"
            : "TONIGHT'S PROMPT FOR \(child.name.uppercased())"

        switch currentPhase {
        case .morning:
            promptBody(label: promptLabel, prompt: PromptLibrary.prompt(for: child.birthday))

        case let .preMoment(minutes):
            Button {
                activeSheet = .before
            } label: {
                VStack(alignment: .leading, spacing: 8) {
                    Text("\(child.name.uppercased()) IN \(minutes) MIN")
                        .sectionLabel()
                        .foregroundStyle(BrandColors.orange)
                    Text(PromptLibrary.prompt(for: child.birthday))
                        .font(BrandTypography.body(15, weight: .semibold))
                        .foregroundStyle(.black)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                    Text("Tap to prepare →")
                        .font(BrandTypography.body(12, weight: .medium))
                        .foregroundStyle(BrandColors.indigo)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(18)
                .background(BrandGradients.warmYellow, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
            .buttonStyle(.plain)

        case .familyMoment:
            VStack(alignment: .leading, spacing: 6) {
                Text("PRESENT WITH \(child.name.uppercased())")
                    .sectionLabel()
                    .foregroundStyle(BrandColors.emerald)
                Text("Be here now.")
                    .font(BrandTypography.body(16, weight: .bold))
                    .foregroundStyle(.black)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(18)
            .background(BrandColors.emerald.opacity(0.1), in: RoundedRectangle(cornerRadius: 16, style: .continuous))

        case .postBedtime, .lateNight:
            if alreadyReflected {
                VStack(alignment: .leading, spacing: 6) {
                    Text("TONIGHT")
                        .sectionLabel()
                        .foregroundStyle(BrandColors.emerald)
                    Text("You've reflected with \(child.name). Rest well.")
                        .font(BrandTypography.body(14, weight: .semibold))
                        .foregroundStyle(.black.opacity(0.75))
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(18)
                .background(BrandColors.emerald.opacity(0.1), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            } else {
                Button {
                    activeSheet = .reflection
                } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("READY TO REFLECT?")
                                .sectionLabel()
                                .foregroundStyle(.white.opacity(0.8))
                            Text("How was tonight with \(child.name)?")
                                .font(BrandTypography.body(15, weight: .semibold))
                                .foregroundStyle(.white)
                                .multilineTextAlignment(.leading)
                        }
                        Spacer()
                        Image(systemName: "heart.fill")
                            .font(.system(size: 18))
                            .foregroundStyle(.white)
                    }
                    .padding(18)
                    .background(BrandGradients.primary, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func promptBody(label: String, prompt: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(label)
                .sectionLabel()
                .foregroundStyle(BrandColors.orange)
            Text(prompt)
                .font(BrandTypography.body(15, weight: .semibold))
                .foregroundStyle(.black)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .background(BrandGradients.warmYellow, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private func lifetimeJourney(child: Child) -> some View {
        let remaining = SaturdayCalculator.saturdaysRemaining(birthday: child.birthday)
        let progress = SaturdayCalculator.progressFraction(birthday: child.birthday)

        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("LIFETIME JOURNEY")
                    .sectionLabel()
                    .foregroundStyle(.black.opacity(0.4))
                Spacer()
                Text("\(remaining) of 940 remaining")
                    .font(BrandTypography.body(11, weight: .medium))
                    .foregroundStyle(.black.opacity(0.5))
            }

            InlineProgressBar(
                fraction: progress,
                height: 8,
                fillStyle: AnyShapeStyle(BrandGradients.primary)
            )
        }
        .padding(16)
        .background(BrandColors.lightCard, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private var memoriesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("RECENT MEMORIES")
                    .sectionLabel()
                    .foregroundStyle(.black.opacity(0.4))
                Spacer()
                Button {
                    openRecap(.monthlyCapsule)
                } label: {
                    HStack(spacing: 4) {
                        Text("Time capsule")
                        Image(systemName: "chevron.right")
                            .font(.system(size: 10, weight: .bold))
                    }
                    .font(BrandTypography.body(12, weight: .medium))
                    .foregroundStyle(BrandColors.indigo)
                }
            }

            if childReflections.isEmpty {
                Text("Memories from your reflections will appear here.")
                    .font(BrandTypography.body(13))
                    .foregroundStyle(.black.opacity(0.4))
                    .padding(.vertical, 12)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(childReflections.prefix(10)) { r in
                            memoryCard(r)
                        }
                    }
                }
            }
        }
    }

    private func memoryCard(_ r: DailyReflection) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(BrandColors.indigo.opacity(0.1))
                .frame(width: 140, height: 90)
                .overlay(Text("📖").font(.system(size: 28)))

            Text(r.date.formatted(.dateTime.weekday(.abbreviated)))
                .font(BrandTypography.body(10, weight: .bold))
                .foregroundStyle(.black.opacity(0.4))

            Text(r.memory ?? "No caption")
                .font(BrandTypography.body(11))
                .foregroundStyle(.black.opacity(0.75))
                .lineLimit(2)
        }
        .frame(width: 140, alignment: .leading)
        .padding(10)
        .background(BrandColors.lightCard, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private var weekDots: some View {
        let presence = StreakCalculator.weekDayPresence(reflections: childReflections)
        let labels = ["M", "T", "W", "T", "F", "S", "S"]

        return Button {
            openRecap(.weeklyRecap)
        } label: {
            VStack(spacing: 10) {
                HStack {
                    Text("THIS WEEK")
                        .sectionLabel()
                        .foregroundStyle(.black.opacity(0.4))
                    Spacer()
                    HStack(spacing: 4) {
                        Text("Recap")
                        Image(systemName: "chevron.right")
                            .font(.system(size: 10, weight: .bold))
                    }
                    .font(BrandTypography.body(11, weight: .medium))
                    .foregroundStyle(BrandColors.indigo)
                }

                HStack {
                    ForEach(0..<7, id: \.self) { i in
                        VStack(spacing: 6) {
                            Text(labels[i])
                                .font(BrandTypography.body(10, weight: .semibold))
                                .foregroundStyle(.black.opacity(0.4))
                            Circle()
                                .fill(presence[i] ? AnyShapeStyle(BrandGradients.presence) : AnyShapeStyle(Color.black.opacity(0.08)))
                                .frame(width: 10, height: 10)
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
            }
            .padding(14)
            .background(BrandColors.lightCard, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Text("No child yet")
                .font(BrandTypography.headline(20, weight: .bold))
            Text("Complete onboarding to get started.")
                .font(BrandTypography.body(13))
                .foregroundStyle(.black.opacity(0.5))
        }
    }

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: .now)
        switch hour {
        case 5..<12: return "Good morning"
        case 12..<17: return "Good afternoon"
        default: return "Good evening"
        }
    }

    private func isActive(_ child: Child) -> Bool {
        (appState?.activeChildId ?? children.first?.id) == child.id
    }

    private func setActive(_ child: Child) {
        appState?.activeChildId = child.id
        try? modelContext.save()
    }
}
