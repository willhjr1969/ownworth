import Foundation
import SwiftData
import WatchConnectivity

/// Receives check-ins from the Apple Watch and sends it today's streak and affirmation.
/// Everything travels directly between the user's own devices.
final class PhoneSync: NSObject, WCSessionDelegate {
    static let shared = PhoneSync()
    private var container: ModelContainer?

    func activate(container: ModelContainer) {
        self.container = container
        guard WCSession.isSupported() else { return }
        WCSession.default.delegate = self
        WCSession.default.activate()
    }

    func push(streak: Int, status: DayStatus, affirmation: String) {
        guard WCSession.isSupported() else { return }
        let session = WCSession.default
        guard session.activationState == .activated, session.isPaired, session.isWatchAppInstalled else { return }
        try? session.updateApplicationContext([
            "streak": streak,
            "morning": status.morning,
            "practice": status.practice,
            "evening": status.evening,
            "affirmation": affirmation,
            "day": Calendar.current.startOfDay(for: .now).timeIntervalSince1970
        ])
    }

    // MARK: WCSessionDelegate

    func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {}
    func sessionDidBecomeInactive(_ session: WCSession) {}
    func sessionDidDeactivate(_ session: WCSession) { WCSession.default.activate() }

    func session(_ session: WCSession, didReceiveUserInfo userInfo: [String: Any] = [:]) {
        guard userInfo["type"] as? String == "checkin",
              let word = userInfo["feeling"] as? String,
              let feeling = Library.feeling(named: word) else { return }
        let time = userInfo["time"] as? Double ?? Date.now.timeIntervalSince1970
        Task { @MainActor in
            guard let container = self.container else { return }
            let context = container.mainContext
            let entry = CheckIn(date: Date(timeIntervalSince1970: time), kind: .moment)
            entry.feeling = feeling.word
            entry.quadrantRaw = feeling.quadrant.rawValue
            entry.valence = feeling.valence
            entry.note = "Logged on Apple Watch"
            context.insert(entry)
            try? context.save()
            await HealthSync.logMood(valence: feeling.valence, date: entry.date, daily: false)
        }
    }
}
