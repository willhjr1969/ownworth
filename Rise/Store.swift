import SwiftUI
import StoreKit

/// Ownworth Plus: an auto-renewing subscription with a free trial on the yearly plan.
@MainActor
@Observable
final class Store {
    static let productIDs = ["ownworth.plus.yearly", "ownworth.plus.monthly"]

    /// Starts from the last known status so members aren't shown locked content (or the
    /// wrong welcome) for the moment it takes StoreKit to confirm the subscription.
    private var purchased = UserDefaults.standard.bool(forKey: "plusCached")

    /// Set after a successful purchase so the app can say thank you once.
    var justPurchased = false
    private var updatesTask: Task<Void, Never>?

    /// In debug builds you can preview Plus from Settings without buying it.
    var debugOverride: Bool = UserDefaults.standard.bool(forKey: "debugPlus") {
        didSet { UserDefaults.standard.set(debugOverride, forKey: "debugPlus") }
    }

    var hasPlus: Bool {
        #if DEBUG
        return purchased || debugOverride
        #else
        return purchased
        #endif
    }

    func start() async {
        if updatesTask == nil {
            updatesTask = Task { [weak self] in
                for await update in StoreKit.Transaction.updates {
                    if case .verified(let transaction) = update {
                        await transaction.finish()
                    }
                    await self?.refresh()
                }
            }
        }
        await refresh()
    }

    func refresh() async {
        var active = false
        for await result in StoreKit.Transaction.currentEntitlements {
            if case .verified(let t) = result,
               Self.productIDs.contains(t.productID),
               t.revocationDate == nil {
                active = true
            }
        }
        purchased = active
        UserDefaults.standard.set(active, forKey: "plusCached")
    }

    func restore() async {
        try? await AppStore.sync()
        await refresh()
    }
}

// MARK: - Paywall

struct PaywallView: View {
    @Environment(Store.self) private var store
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        SubscriptionStoreView(productIDs: Store.productIDs) {
            PaywallHeader()
        }
        .subscriptionStoreControlStyle(.picker)
        .subscriptionStoreButtonLabel(.multiline)
        .storeButton(.visible, for: .restorePurchases)
        .storeButton(.visible, for: .cancellation)
        .subscriptionStorePolicyDestination(url: Links.privacy, for: .privacyPolicy)
        .subscriptionStorePolicyDestination(url: Links.terms, for: .termsOfService)
        .onInAppPurchaseCompletion { _, result in
            if case .success(.success(_)) = result {
                await store.refresh()
                dismiss()
                try? await Task.sleep(for: .seconds(0.4))
                store.justPurchased = true
            }
        }
        .tint(Theme.coral)
        .containerBackground(for: .subscriptionStoreFullHeight) {
            ZStack {
                Theme.evergreen
                LinearGradient(colors: [Color(hex: 0x24302B), Color(hex: 0x0A0D0C)], startPoint: .top, endPoint: .bottom)
            }
        }
        .environment(\.colorScheme, .dark)
    }
}

struct PaywallHeader: View {
    private struct Perk: Identifiable {
        let symbol: String, title: String, detail: String
        var id: String { title }
    }
    private let perks = [
        Perk(symbol: "map", title: "Every guided journey", detail: "Eleven more programmes and 59 more days: inner critic, perfectionism, imposter feelings, boundaries, rest and more"),
        Perk(symbol: "chart.line.uptrend.xyaxis", title: "Deeper insights", detail: "30- and 90-day trends, and what lifts your mood"),
        Perk(symbol: "app.badge", title: "Exclusive app icons", detail: "Ivory, champagne and midnight versions of the Ownworth icon"),
        Perk(symbol: "sparkles", title: "All affirmation collections", detail: "Eight collections, including confidence, belonging and love & connection"),
        Perk(symbol: "heart.text.square", title: "Support an independent app", detail: "No ads. Your journal stays on your iPhone.")
    ]

    var body: some View {
        VStack(spacing: 20) {
            SkyView(date: .now, glow: 1)
                .frame(height: 150)
                .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
                .overlay(alignment: .bottomLeading) {
                    Text("Ownworth Plus")
                        .font(.serif(.largeTitle))
                        .foregroundStyle(.white)
                        .padding(18)
                }

            Text("Everything you need to build a kinder, steadier relationship with yourself.")
                .font(.serif(.title3, weight: .regular))
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)

            VStack(alignment: .leading, spacing: 14) {
                ForEach(perks) { perk in
                    HStack(alignment: .top, spacing: 14) {
                        Image(systemName: perk.symbol)
                            .font(.title3)
                            .foregroundStyle(Theme.coral)
                            .frame(width: 28)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(L(perk.title)).font(.headline).foregroundStyle(.white)
                            Text(L(perk.detail)).font(.subheadline).foregroundStyle(.white.opacity(0.7))
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Text("Payment is charged to your Apple Account when you confirm. Subscriptions renew automatically at the price shown unless cancelled at least 24 hours before the end of the current period. If you start a free trial, any unused portion ends when you subscribe. Manage or cancel anytime in Settings › your name › Subscriptions.")
                .font(.caption2)
                .foregroundStyle(.white.opacity(0.6))
                .multilineTextAlignment(.center)
        }
        .padding(.horizontal, 20)
        .padding(.top, 12)
    }
}

/// Wraps any Plus-only control: shows the paywall when the user doesn't have Plus.
struct PlusGate<Content: View>: View {
    @Environment(Store.self) private var store
    @State private var showPaywall = false
    let action: () -> Void
    @ViewBuilder let label: () -> Content

    var body: some View {
        Button {
            if store.hasPlus { action() } else { showPaywall = true }
        } label: {
            label()
        }
        .sheet(isPresented: $showPaywall) { PaywallView() }
    }
}
