import SwiftUI

struct PaywallView: View {
    let childName: String
    let saturdaysRemaining: Int
    let trialDaysRemaining: Int
    let isInOnboarding: Bool

    let onStartTrial: () -> Void
    let onPurchaseComplete: (SubscriptionPlan) -> Void
    let onSkip: (() -> Void)?

    @Environment(\.dismiss) private var dismiss
    @State private var manager = SubscriptionManager.shared
    @State private var selectedPlan: SubscriptionPlan = .annual
    @State private var purchaseError: String?

    var body: some View {
        ZStack {
            BrandColors.darkBackground.ignoresSafeArea()

            ScrollView {
                VStack(spacing: 20) {
                    if isInOnboarding {
                        trialBanner
                    }
                    emotionalHeader
                    planCards
                    socialProof
                    purchaseCTA
                    if onSkip != nil {
                        skipButton
                    }
                    fineprint
                    restoreButton
                }
                .padding(20)
                .padding(.bottom, 24)
            }
        }
        .task {
            await manager.loadProducts()
        }
    }

    private var trialBanner: some View {
        HStack(spacing: 6) {
            Text("🎉")
            Text(trialDaysRemaining >= 7
                 ? "Your 7-day free trial is active"
                 : "\(trialDaysRemaining) day\(trialDaysRemaining == 1 ? "" : "s") left in your trial")
                .font(BrandTypography.body(12, weight: .semibold))
                .foregroundStyle(.white.opacity(0.85))
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .background(Color.white.opacity(0.08), in: Capsule())
        .padding(.top, 8)
    }

    private var emotionalHeader: some View {
        VStack(spacing: 8) {
            Text("\(saturdaysRemaining) Saturdays left with \(childName).")
                .font(BrandTypography.headline(20, weight: .bold))
                .tracking(-0.4)
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
            Text("Make every one count.")
                .font(BrandTypography.body(14))
                .foregroundStyle(.white.opacity(0.5))
        }
        .padding(.top, 8)
    }

    private var planCards: some View {
        VStack(spacing: 12) {
            planCard(.annual)
            planCard(.monthly)
            planCard(.lifetime)
        }
    }

    @ViewBuilder
    private func planCard(_ plan: SubscriptionPlan) -> some View {
        let isSelected = selectedPlan == plan
        let isAnnual = plan == .annual

        Button {
            HapticFeedback.selection()
            selectedPlan = plan
        } label: {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 8) {
                        Text(plan.displayName)
                            .font(BrandTypography.body(14, weight: .semibold))
                            .foregroundStyle(.white.opacity(0.85))
                        if isAnnual {
                            Text("BEST VALUE")
                                .font(BrandTypography.body(9, weight: .heavy))
                                .tracking(0.8)
                                .foregroundStyle(BrandColors.darkBackground)
                                .padding(.horizontal, 8).padding(.vertical, 3)
                                .background(BrandColors.amberBright, in: Capsule())
                        }
                    }

                    pricingBody(for: plan)
                }

                Spacer()

                Circle()
                    .strokeBorder(isSelected ? Color.white : Color.white.opacity(0.3), lineWidth: 2)
                    .background(
                        Circle().fill(isSelected ? Color.white : .clear)
                            .frame(width: 10, height: 10)
                    )
                    .frame(width: 22, height: 22)
            }
            .padding(18)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(Color.white.opacity(isSelected ? 0.08 : 0.04))
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .stroke(
                                isSelected ? AnyShapeStyle(BrandGradients.primary) : AnyShapeStyle(Color.white.opacity(0.1)),
                                lineWidth: isSelected ? 2 : 1
                            )
                    )
                    .shadow(color: isSelected ? BrandColors.indigo.opacity(0.3) : .clear, radius: 12, y: 4)
            )
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private func pricingBody(for plan: SubscriptionPlan) -> some View {
        switch plan {
        case .annual:
            VStack(alignment: .leading, spacing: 4) {
                if let annualPrice = manager.priceString(for: .annual) {
                    if let trial = manager.freeTrialLength(for: .annual) {
                        Text("\(trial) free trial")
                            .font(BrandTypography.body(11, weight: .heavy))
                            .foregroundStyle(BrandColors.emerald)
                            .tracking(0.5)
                    } else if let monthlyTimes12 = manager.monthlyTimes12String() {
                        HStack(spacing: 6) {
                            Text(monthlyTimes12)
                                .font(BrandTypography.body(11))
                                .foregroundStyle(.white.opacity(0.4))
                                .strikethrough()
                            Text("·")
                                .foregroundStyle(.white.opacity(0.3))
                            Text("35% off monthly")
                                .font(BrandTypography.body(11, weight: .semibold))
                                .foregroundStyle(BrandColors.emerald)
                        }
                    }
                    Text(manager.freeTrialLength(for: .annual) != nil ? "then \(annualPrice)/year" : "\(annualPrice)/year")
                        .font(BrandTypography.display(22, weight: .heavy))
                        .foregroundStyle(.white)
                    if let weekly = manager.standardWeeklyPrice(for: .annual) {
                        Text("\(weekly)/week")
                            .font(BrandTypography.body(13, weight: .semibold))
                            .foregroundStyle(BrandColors.amberBright)
                    }
                    Text("Auto-renews yearly. Cancel anytime.")
                        .font(BrandTypography.body(10))
                        .foregroundStyle(.white.opacity(0.4))
                } else {
                    pricingSkeleton
                }
            }

        case .monthly:
            VStack(alignment: .leading, spacing: 4) {
                if let monthlyPrice = manager.priceString(for: .monthly) {
                    if let trial = manager.freeTrialLength(for: .monthly) {
                        Text("\(trial) free trial")
                            .font(BrandTypography.body(11, weight: .heavy))
                            .foregroundStyle(BrandColors.emerald)
                            .tracking(0.5)
                    }
                    Text(manager.freeTrialLength(for: .monthly) != nil ? "then \(monthlyPrice)/month" : "\(monthlyPrice)/month")
                        .font(BrandTypography.display(18, weight: .heavy))
                        .foregroundStyle(.white)
                    if let weekly = manager.standardWeeklyPrice(for: .monthly) {
                        Text("\(weekly)/week")
                            .font(BrandTypography.body(12, weight: .medium))
                            .foregroundStyle(.white.opacity(0.6))
                    }
                    Text("Auto-renews monthly. Cancel anytime.")
                        .font(BrandTypography.body(10))
                        .foregroundStyle(.white.opacity(0.4))
                } else {
                    pricingSkeleton
                }
            }

        case .lifetime:
            VStack(alignment: .leading, spacing: 4) {
                if let lifetimePrice = manager.priceString(for: .lifetime) {
                    Text("\(lifetimePrice) one-time")
                        .font(BrandTypography.display(18, weight: .heavy))
                        .foregroundStyle(.white)
                    Text("Pay once. Present forever.")
                        .font(BrandTypography.body(12))
                        .foregroundStyle(.white.opacity(0.5))
                    Text("Less than a family dinner out")
                        .font(BrandTypography.body(11, weight: .medium))
                        .foregroundStyle(BrandColors.amberBright)
                } else {
                    pricingSkeleton
                }
            }
        }
    }

    private var pricingSkeleton: some View {
        VStack(alignment: .leading, spacing: 6) {
            RoundedRectangle(cornerRadius: 4, style: .continuous)
                .fill(Color.white.opacity(0.08))
                .frame(width: 120, height: 22)
            RoundedRectangle(cornerRadius: 3, style: .continuous)
                .fill(Color.white.opacity(0.06))
                .frame(width: 80, height: 12)
        }
        .padding(.vertical, 2)
    }

    private var socialProof: some View {
        Text("Research across 50,000+ families: phone distraction during family time impacts children's emotional development. Choose presence.")
            .font(BrandTypography.body(11))
            .foregroundStyle(.white.opacity(0.4))
            .multilineTextAlignment(.center)
            .lineSpacing(3)
            .padding(.horizontal, 12)
    }

    private var purchaseCTA: some View {
        VStack(spacing: 8) {
            Button {
                Task {
                    if await manager.purchase(selectedPlan) {
                        HapticFeedback.success()
                        onPurchaseComplete(selectedPlan)
                        if !isInOnboarding { dismiss() }
                    } else {
                        purchaseError = "Purchase didn't complete."
                    }
                }
            } label: {
                HStack {
                    if manager.isPurchasing {
                        ProgressView().tint(.white)
                    }
                    Text(ctaTitle)
                        .font(BrandTypography.body(16, weight: .semibold))
                        .foregroundStyle(.white)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(BrandGradients.primary, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                .shadow(color: BrandColors.indigo.opacity(0.4), radius: 16, y: 6)
            }
            .disabled(manager.isPurchasing || manager.products[selectedPlan] == nil)
            .opacity(manager.products[selectedPlan] == nil ? 0.6 : 1)

            if let trialSubtitle {
                Text(trialSubtitle)
                    .font(BrandTypography.body(12, weight: .medium))
                    .foregroundStyle(.white.opacity(0.75))
                    .multilineTextAlignment(.center)
                    .padding(.top, 2)
            }

            if let purchaseError {
                Text(purchaseError)
                    .font(BrandTypography.body(11))
                    .foregroundStyle(BrandColors.rose)
            }
        }
    }

    private var ctaTitle: String {
        if selectedPlan == .lifetime { return "Get lifetime access" }
        if let trial = manager.freeTrialLength(for: selectedPlan) {
            return "Start \(trial) free trial"
        }
        if let price = manager.priceString(for: selectedPlan) {
            let unit = selectedPlan == .monthly ? "month" : "year"
            return "Subscribe for \(price)/\(unit)"
        }
        return "Subscribe now"
    }

    private var trialSubtitle: String? {
        guard selectedPlan != .lifetime else { return nil }
        guard let trial = manager.freeTrialLength(for: selectedPlan),
              let price = manager.priceString(for: selectedPlan) else { return nil }
        let unit = selectedPlan == .monthly ? "month" : "year"
        return "Free for \(trial), then \(price) per \(unit). Cancel anytime."
    }

    private var skipButton: some View {
        Button {
            HapticFeedback.light()
            onStartTrial()
            onSkip?()
        } label: {
            Text(isInOnboarding ? "Start free trial — decide later" : "Not now")
                .font(BrandTypography.body(13, weight: .medium))
                .foregroundStyle(.white.opacity(0.35))
        }
    }

    private var fineprint: some View {
        VStack(spacing: 10) {
            Text("Subscriptions auto-renew until cancelled. Payment is charged to your Apple ID at the end of any free trial. Cancel anytime at least 24 hours before the renewal date in iOS Settings → Apple ID → Subscriptions.")
                .font(BrandTypography.body(10))
                .foregroundStyle(.white.opacity(0.35))
                .multilineTextAlignment(.center)
                .lineSpacing(2)

            HStack(spacing: 14) {
                Link("Privacy Policy", destination: AppLinks.privacyPolicy)
                Text("·").foregroundStyle(.white.opacity(0.25))
                Link("Terms of Use", destination: AppLinks.termsOfService)
            }
            .font(BrandTypography.body(11, weight: .medium))
            .foregroundStyle(.white.opacity(0.55))
        }
        .padding(.horizontal, 8)
    }

    private var restoreButton: some View {
        Button {
            Task {
                await manager.restorePurchases()
                if manager.entitledPlan != nil {
                    if let plan = manager.entitledPlan {
                        onPurchaseComplete(plan)
                    }
                }
            }
        } label: {
            Text("Restore purchases")
                .font(BrandTypography.body(11, weight: .medium))
                .foregroundStyle(.white.opacity(0.4))
        }
    }
}
