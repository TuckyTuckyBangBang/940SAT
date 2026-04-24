import Foundation
import StoreKit
import Observation

enum SubscriptionPlan: String, CaseIterable, Identifiable {
    case monthly = "PM1"
    case annual = "PM2"
    case lifetime = "940Saturdays.lifetime"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .monthly: return "Monthly"
        case .annual: return "Annual"
        case .lifetime: return "Lifetime"
        }
    }

    var isSubscription: Bool {
        self != .lifetime
    }
}

@Observable
@MainActor
final class SubscriptionManager {
    static let shared = SubscriptionManager()

    var products: [SubscriptionPlan: Product] = [:]
    var entitledPlan: SubscriptionPlan?
    var isLoadingProducts: Bool = false
    var isPurchasing: Bool = false

    private var updatesTask: Task<Void, Never>?

    private init() {
        updatesTask = listenForUpdates()
    }

    func loadProducts() async {
        isLoadingProducts = true
        defer { isLoadingProducts = false }

        do {
            let ids = SubscriptionPlan.allCases.map { $0.rawValue }
            let fetched = try await Product.products(for: ids)
            var map: [SubscriptionPlan: Product] = [:]
            for product in fetched {
                if let plan = SubscriptionPlan(rawValue: product.id) {
                    map[plan] = product
                }
            }
            products = map
        } catch {
            print("Failed to load products: \(error)")
        }

        await refreshEntitlements()
    }

    func refreshEntitlements() async {
        var active: SubscriptionPlan?
        for await entitlement in Transaction.currentEntitlements {
            if case .verified(let transaction) = entitlement,
               let plan = SubscriptionPlan(rawValue: transaction.productID),
               transaction.revocationDate == nil {
                active = plan
                if plan == .lifetime { break }
            }
        }
        entitledPlan = active
    }

    @discardableResult
    func purchase(_ plan: SubscriptionPlan) async -> Bool {
        guard let product = products[plan] else { return false }
        isPurchasing = true
        defer { isPurchasing = false }

        do {
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                if case .verified(let transaction) = verification {
                    await transaction.finish()
                    await refreshEntitlements()
                    return true
                }
                return false
            case .userCancelled, .pending:
                return false
            @unknown default:
                return false
            }
        } catch {
            print("Purchase failed: \(error)")
            return false
        }
    }

    func restorePurchases() async {
        try? await AppStore.sync()
        await refreshEntitlements()
    }

    private func listenForUpdates() -> Task<Void, Never> {
        Task { [weak self] in
            for await update in Transaction.updates {
                if case .verified(let transaction) = update {
                    await transaction.finish()
                    await self?.refreshEntitlements()
                }
            }
        }
    }

    // MARK: - Pricing helpers

    func priceString(for plan: SubscriptionPlan) -> String? {
        products[plan]?.displayPrice
    }

    func introPriceString(for plan: SubscriptionPlan) -> String? {
        guard let product = products[plan],
              let sub = product.subscription,
              let intro = sub.introductoryOffer else { return nil }
        return intro.displayPrice
    }

    func standardWeeklyPrice(for plan: SubscriptionPlan) -> String? {
        guard let product = products[plan], let sub = product.subscription else {
            if plan == .lifetime, let product = products[plan] {
                return product.displayPrice
            }
            return nil
        }
        let period = sub.subscriptionPeriod
        let weeks = weeksFor(period: period)
        guard weeks > 0 else { return nil }
        let weekly = (product.price as NSDecimalNumber).doubleValue / weeks
        return currencyFormatter(for: product).string(from: NSNumber(value: weekly))
    }

    func monthlyTimes12String() -> String? {
        guard let monthly = products[.monthly] else { return nil }
        let total = (monthly.price as NSDecimalNumber).doubleValue * 12
        return currencyFormatter(for: monthly).string(from: NSNumber(value: total))
    }

    /// Returns a human-readable trial length (e.g. "7-day" or "1-month") if the plan has a free intro offer.
    func freeTrialLength(for plan: SubscriptionPlan) -> String? {
        guard let product = products[plan],
              let sub = product.subscription,
              let intro = sub.introductoryOffer,
              intro.paymentMode == .freeTrial else { return nil }
        let count = intro.period.value
        let unit: String
        switch intro.period.unit {
        case .day: unit = count == 1 ? "day" : "day"
        case .week: unit = count == 1 ? "week" : "week"
        case .month: unit = count == 1 ? "month" : "month"
        case .year: unit = count == 1 ? "year" : "year"
        @unknown default: return nil
        }
        // Normalize 1 week → "7-day", 2 weeks → "14-day"
        if intro.period.unit == .week {
            return "\(count * 7)-day"
        }
        return "\(count)-\(unit)"
    }

    func introWeeklyPrice(for plan: SubscriptionPlan) -> String? {
        guard let product = products[plan],
              let sub = product.subscription,
              let intro = sub.introductoryOffer else { return nil }
        let weeks = weeksFor(period: intro.period)
        guard weeks > 0 else { return nil }
        let weekly = (intro.price as NSDecimalNumber).doubleValue / weeks
        return currencyFormatter(for: product).string(from: NSNumber(value: weekly))
    }

    private func weeksFor(period: Product.SubscriptionPeriod) -> Double {
        let count = Double(period.value)
        switch period.unit {
        case .day: return count / 7.0
        case .week: return count
        case .month: return count * 4.345
        case .year: return count * 52.143
        @unknown default: return 0
        }
    }

    private func currencyFormatter(for product: Product) -> NumberFormatter {
        let f = NumberFormatter()
        f.numberStyle = .currency
        f.locale = product.priceFormatStyle.locale
        f.maximumFractionDigits = 2
        return f
    }
}
