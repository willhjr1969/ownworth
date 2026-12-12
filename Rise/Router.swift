import SwiftUI
import AppIntents

/// Places Siri, Shortcuts and widgets can open directly.
enum Destination: String, Identifiable {
    case checkIn, morning, vault, breathe, journal, worth
    var id: String { rawValue }
}

@MainActor
@Observable
final class Router {
    static let shared = Router()
    static let scheme = "ownworth"

    var sheet: Destination?

    /// ownworth://checkin, ownworth://morning, ownworth://vault, ownworth://breathe, ownworth://journal, ownworth://worth
    func handle(_ url: URL) {
        guard url.scheme == Self.scheme else { return }
        switch url.host {
        case "checkin": sheet = .checkIn
        case "morning": sheet = .morning
        case "vault": sheet = .vault
        case "breathe": sheet = .breathe
        case "journal": sheet = .journal
        case "worth": sheet = .worth
        default: break
        }
    }
}

/// Presents whatever the router asks for, above the tabs.
struct RouterSheet: View {
    let destination: Destination

    var body: some View {
        switch destination {
        case .checkIn: CheckInFlow(kind: .moment, prompt: nil)
        case .morning: MorningView()
        case .vault: NavigationStack { WorthVaultView() }
        case .breathe: NavigationStack { CompassionBreakView() }
        case .journal: NavigationStack { HistoryView() }
        case .worth: SelfWorthCheckView()
        }
    }
}

// MARK: - App Intents (Siri, Shortcuts, Spotlight)

struct CheckInIntent: AppIntent {
    static let title: LocalizedStringResource = "Check In"
    static let description = IntentDescription("Name how you're feeling right now.")
    static let openAppWhenRun = true

    @MainActor
    func perform() async throws -> some IntentResult {
        Router.shared.sheet = .checkIn
        return .result()
    }
}

struct MorningIntentionIntent: AppIntent {
    static let title: LocalizedStringResource = "Set Morning Intention"
    static let description = IntentDescription("Choose how you want to show up today.")
    static let openAppWhenRun = true

    @MainActor
    func perform() async throws -> some IntentResult {
        Router.shared.sheet = .morning
        return .result()
    }
}

struct OpenVaultIntent: AppIntent {
    static let title: LocalizedStringResource = "Open Worth Vault"
    static let description = IntentDescription("Read the evidence of your wins and strengths.")
    static let openAppWhenRun = true

    @MainActor
    func perform() async throws -> some IntentResult {
        Router.shared.sheet = .vault
        return .result()
    }
}

struct CompassionBreakIntent: AppIntent {
    static let title: LocalizedStringResource = "Start Self-Compassion Break"
    static let description = IntentDescription("A short guided breathing break.")
    static let openAppWhenRun = true

    @MainActor
    func perform() async throws -> some IntentResult {
        Router.shared.sheet = .breathe
        return .result()
    }
}

struct RiseShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(intent: CheckInIntent(),
                    phrases: ["Check in with \(.applicationName)", "Log how I feel in \(.applicationName)"],
                    shortTitle: "Check In",
                    systemImageName: "heart.text.square")
        AppShortcut(intent: MorningIntentionIntent(),
                    phrases: ["Set my intention in \(.applicationName)"],
                    shortTitle: "Morning Intention",
                    systemImageName: "sunrise")
        AppShortcut(intent: OpenVaultIntent(),
                    phrases: ["Open my Worth Vault in \(.applicationName)"],
                    shortTitle: "Worth Vault",
                    systemImageName: "lock.shield")
        AppShortcut(intent: CompassionBreakIntent(),
                    phrases: ["Start a self-compassion break in \(.applicationName)"],
                    shortTitle: "Compassion Break",
                    systemImageName: "heart")
    }
}
