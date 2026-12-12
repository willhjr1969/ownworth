import Foundation
import SwiftUI
import SwiftData
import UserNotifications
import LocalAuthentication
import HealthKit
import WidgetKit

// MARK: - Links

enum Links {
    // Replace with the address where you publish your privacy policy (see PRIVACY_POLICY.md).
    static let privacy = URL(string: "https://willhjr1969.github.io/ownworth/privacy.html")!
    // Replace with the address where you publish your Terms of Use (see TERMS_OF_USE.md).
    static let terms = URL(string: "https://willhjr1969.github.io/ownworth/terms.html")!
    // Apple's standard licence agreement, which your Terms build on.
    static let appleEULA = URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")!
}

// MARK: - Shared with the widget

enum WidgetBridge {
    static var appGroup: String {
        Bundle.main.object(forInfoDictionaryKey: "RiseAppGroup") as? String ?? "group.com.williehouston.ownworth"
    }

    static func update(streak: Int, status: DayStatus, name: String) {
        guard let d = UserDefaults(suiteName: appGroup) else { return }
        d.set(streak, forKey: "w.streak")
        d.set(status.morning, forKey: "w.morning")
        d.set(status.practice, forKey: "w.practice")
        d.set(status.evening, forKey: "w.evening")
        d.set(Calendar.current.startOfDay(for: .now).timeIntervalSince1970, forKey: "w.day")
        d.set(Library.affirmationOfTheDay(), forKey: "w.affirmation")
        d.set(name, forKey: "w.name")
        WidgetCenter.shared.reloadAllTimelines()
        PhoneSync.shared.push(streak: streak, status: status, affirmation: Library.affirmationOfTheDay())
    }

    static func reset() {
        guard let d = UserDefaults(suiteName: appGroup) else { return }
        ["w.streak", "w.morning", "w.practice", "w.evening", "w.day", "w.name"].forEach { d.removeObject(forKey: $0) }
        WidgetCenter.shared.reloadAllTimelines()
    }
}

// MARK: - Reminders

enum Reminders {
    static let morningKey = "remindMorning", eveningKey = "remindEvening"
    static let morningTimeKey = "morningMinutes", eveningTimeKey = "eveningMinutes"

    private static let morningLines = [
        "Set one intention for today. It takes thirty seconds.",
        "How do you want to show up today?",
        "A new day, the same worth. Choose your word for today.",
        "Start gently. What matters most today?",
        "Before the day gets loud, check in with yourself.",
        "One brave thing today. What will it be?",
        "Good morning. Your intention is waiting."
    ]
    private static let eveningLines = [
        "What went well today? Three small wins is enough.",
        "Close the day kindly. How are you, really?",
        "Name one thing you handled well today.",
        "Before you sleep, let your wins land.",
        "How did you speak to yourself today?",
        "Your evening reflection is ready.",
        "You made it through today. Notice what you did right."
    ]

    static func requestPermission() async -> Bool {
        (try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge])) ?? false
    }

    /// Reads the saved settings and (re)schedules both reminders.
    static func reschedule() {
        let d = UserDefaults.standard
        let center = UNUserNotificationCenter.current()
        let ids = (1...7).flatMap { ["rise.morning.\($0)", "rise.evening.\($0)", "rise.boost.\($0)"] }
        center.removePendingNotificationRequests(withIdentifiers: ids)
        let name = d.string(forKey: "name") ?? ""

        if d.bool(forKey: morningKey) {
            let minutes = d.object(forKey: morningTimeKey) as? Int ?? 8 * 60
            schedule(prefix: "rise.morning", title: name.isEmpty ? L("Good morning") : L("Good morning, %@", name), lines: morningLines.map(tr), minutes: minutes)
        }
        if d.bool(forKey: Encouragement.middayKey) {
            let picks = Array(Encouragement.lines.shuffled().prefix(7)).map(tr)
            schedule(prefix: "rise.boost", title: L("A little encouragement"), lines: picks, minutes: 12 * 60 + 30)
        }
        if d.bool(forKey: eveningKey) {
            let minutes = d.object(forKey: eveningTimeKey) as? Int ?? 20 * 60 + 30
            schedule(prefix: "rise.evening", title: L("Evening reflection"), lines: eveningLines.map(tr), minutes: minutes)
        }
    }

    private static func schedule(prefix: String, title: String, lines: [String], minutes: Int) {
        let center = UNUserNotificationCenter.current()
        for weekday in 1...7 {
            let content = UNMutableNotificationContent()
            content.title = title
            content.body = lines[weekday - 1]
            content.sound = .default
            var when = DateComponents()
            when.weekday = weekday
            when.hour = minutes / 60
            when.minute = minutes % 60
            let trigger = UNCalendarNotificationTrigger(dateMatching: when, repeats: true)
            center.add(UNNotificationRequest(identifier: "\(prefix).\(weekday)", content: content, trigger: trigger))
        }
    }
}

// MARK: - Apple Health (State of Mind + Mindful Minutes)

enum HealthSync {
    static let enabledKey = "healthOn"
    private static let store = HKHealthStore()

    static var isAvailable: Bool { HKHealthStore.isHealthDataAvailable() }

    static func requestAccess() async -> Bool {
        guard isAvailable else { return false }
        let types: Set<HKSampleType> = [HKObjectType.stateOfMindType(), HKCategoryType(.mindfulSession)]
        do {
            try await store.requestAuthorization(toShare: types, read: [])
            return true
        } catch {
            return false
        }
    }

    static func logMood(valence: Double, date: Date, daily: Bool) async {
        guard UserDefaults.standard.bool(forKey: enabledKey), isAvailable else { return }
        let sample = HKStateOfMind(date: date,
                                   kind: daily ? .dailyMood : .momentaryEmotion,
                                   valence: max(-1, min(1, valence)),
                                   labels: [],
                                   associations: [])
        try? await store.save(sample)
    }

    static func logMindful(start: Date, end: Date) async {
        guard UserDefaults.standard.bool(forKey: enabledKey), isAvailable else { return }
        let sample = HKCategorySample(type: HKCategoryType(.mindfulSession),
                                      value: HKCategoryValue.notApplicable.rawValue,
                                      start: start, end: end)
        try? await store.save(sample)
    }
}

// MARK: - Face ID lock

@MainActor
@Observable
final class AppLock {
    var enabled: Bool {
        didSet {
            UserDefaults.standard.set(enabled, forKey: "lockEnabled")
            if !enabled { unlocked = true }
        }
    }
    private(set) var unlocked: Bool

    var isLocked: Bool { enabled && !unlocked }

    init() {
        let on = UserDefaults.standard.bool(forKey: "lockEnabled")
        enabled = on
        unlocked = !on
    }

    func relock() { if enabled { unlocked = false } }

    var biometryName: String {
        let ctx = LAContext()
        _ = ctx.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: nil)
        switch ctx.biometryType {
        case .faceID: return "Face ID"
        case .touchID: return "Touch ID"
        case .opticID: return "Optic ID"
        default: return "Passcode"
        }
    }

    func authenticate() {
        let ctx = LAContext()
        var error: NSError?
        guard ctx.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error) else {
            unlocked = true
            return
        }
        ctx.evaluatePolicy(.deviceOwnerAuthentication, localizedReason: "Unlock your Ownworth journal") { success, _ in
            Task { @MainActor in
                if success { self.unlocked = true }
            }
        }
    }
}

// MARK: - Export & erase

struct JournalExport: Codable {
    struct CheckInDTO: Codable {
        var date: Date; var kind: String; var feeling: String?; var valence: Double?
        var contexts: [String]; var wins: [String]; var intentionValue: String?; var intention: String?; var note: String?
    }
    struct ReframeDTO: Codable {
        var date: Date; var situation: String; var thought: String; var trap: String
        var balanced: String; var beliefBefore: Int; var beliefAfter: Int
    }
    struct VaultDTO: Codable { var date: Date; var kind: String; var text: String; var source: String? }
    struct StepDTO: Codable { var date: Date; var journey: String; var day: Int; var response: String }
    struct WorthDTO: Codable { var date: Date; var score: Int; var answers: [Int] }

    var exported: Date
    var checkIns: [CheckInDTO]
    var reframes: [ReframeDTO]
    var vault: [VaultDTO]
    var journeySteps: [StepDTO]
    var selfWorthChecks: [WorthDTO]

    @MainActor
    static func makeFile(context: ModelContext) -> URL? {
        let checkIns = (try? context.fetch(FetchDescriptor<CheckIn>(sortBy: [SortDescriptor(\.date)]))) ?? []
        let reframes = (try? context.fetch(FetchDescriptor<Reframe>(sortBy: [SortDescriptor(\.date)]))) ?? []
        let vault = (try? context.fetch(FetchDescriptor<VaultItem>(sortBy: [SortDescriptor(\.date)]))) ?? []
        let steps = (try? context.fetch(FetchDescriptor<JourneyStep>(sortBy: [SortDescriptor(\.date)]))) ?? []
        let worth = (try? context.fetch(FetchDescriptor<SelfWorthCheck>(sortBy: [SortDescriptor(\.date)]))) ?? []
        guard !(checkIns.isEmpty && reframes.isEmpty && vault.isEmpty && steps.isEmpty && worth.isEmpty) else { return nil }

        let export = JournalExport(
            exported: .now,
            checkIns: checkIns.map { CheckInDTO(date: $0.date, kind: $0.kindRaw, feeling: $0.feeling, valence: $0.valence, contexts: $0.contexts, wins: $0.wins, intentionValue: $0.intentionValue, intention: $0.intention, note: $0.note) },
            reframes: reframes.map { ReframeDTO(date: $0.date, situation: $0.situation, thought: $0.thought, trap: $0.trap, balanced: $0.balanced, beliefBefore: $0.beliefBefore, beliefAfter: $0.beliefAfter) },
            vault: vault.map { VaultDTO(date: $0.date, kind: $0.kindRaw, text: $0.text, source: $0.source) },
            journeySteps: steps.map { StepDTO(date: $0.date, journey: $0.journeyID, day: $0.day, response: $0.response) },
            selfWorthChecks: worth.map { WorthDTO(date: $0.date, score: $0.score, answers: $0.answers) })

        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("Ownworth journal \(f.string(from: .now)).json")
        do {
            try encoder.encode(export).write(to: url, options: .atomic)
            return url
        } catch {
            return nil
        }
    }

    @MainActor
    static func eraseAll(context: ModelContext) {
        try? context.delete(model: CheckIn.self)
        try? context.delete(model: Reframe.self)
        try? context.delete(model: VaultItem.self)
        try? context.delete(model: JourneyStep.self)
        try? context.delete(model: PracticeLog.self)
        try? context.delete(model: SelfWorthCheck.self)
        try? context.save()
        WidgetBridge.reset()
    }
}
