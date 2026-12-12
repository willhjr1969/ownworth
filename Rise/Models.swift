import Foundation
import SwiftData

enum CheckInKind: String, Codable {
    case morning, evening, moment
}

/// A morning intention, an evening reflection, or an in-the-moment feelings check-in.
@Model
final class CheckIn {
    var date: Date = Date.now
    var kindRaw: String = CheckInKind.moment.rawValue
    var feeling: String?
    var quadrantRaw: String?
    var valence: Double?
    var contexts: [String] = []
    var wins: [String] = []
    var intentionValue: String?
    var intention: String?
    var note: String?
    var prompt: String?

    init(date: Date = .now, kind: CheckInKind) {
        self.date = date
        self.kindRaw = kind.rawValue
    }

    var kind: CheckInKind { CheckInKind(rawValue: kindRaw) ?? .moment }
    var quadrant: Quadrant? { quadrantRaw.flatMap(Quadrant.init(rawValue:)) }
}

/// A completed thought record.
@Model
final class Reframe {
    var date: Date = Date.now
    var situation: String = ""
    var thought: String = ""
    var trap: String = ""
    var balanced: String = ""
    var beliefBefore: Int = 0
    var beliefAfter: Int = 0

    init(situation: String, thought: String, trap: String, balanced: String, beliefBefore: Int, beliefAfter: Int) {
        self.situation = situation
        self.thought = thought
        self.trap = trap
        self.balanced = balanced
        self.beliefBefore = beliefBefore
        self.beliefAfter = beliefAfter
    }
}

enum VaultKind: String, CaseIterable, Identifiable, Codable {
    case win, kindWords, strength, proud
    var id: String { rawValue }
    var title: String {
        switch self {
        case .win: L("Win")
        case .kindWords: L("Kind words")
        case .strength: L("Strength")
        case .proud: L("Proud moment")
        }
    }
    var symbol: String {
        switch self {
        case .win: "checkmark.seal"
        case .kindWords: "quote.opening"
        case .strength: "bolt.heart"
        case .proud: "star"
        }
    }
    var placeholder: String {
        switch self {
        case .win: L("Finished the project draft on time")
        case .kindWords: L("“You always make people feel welcome.”")
        case .strength: L("I stay calm when others panic")
        case .proud: L("I spoke up for myself in the meeting")
        }
    }
}

/// Evidence for the days you forget: wins, kind words, strengths, proud moments.
@Model
final class VaultItem {
    var date: Date = Date.now
    var kindRaw: String = VaultKind.win.rawValue
    var text: String = ""
    var source: String?

    init(kind: VaultKind, text: String, source: String? = nil, date: Date = .now) {
        self.kindRaw = kind.rawValue
        self.text = text
        self.source = source
        self.date = date
    }

    var kind: VaultKind { VaultKind(rawValue: kindRaw) ?? .win }
}

/// One completed day of a journey.
@Model
final class JourneyStep {
    var journeyID: String = ""
    var day: Int = 1
    var date: Date = Date.now
    var response: String = ""

    init(journeyID: String, day: Int, response: String) {
        self.journeyID = journeyID
        self.day = day
        self.response = response
    }
}

enum PracticeKind: String, Codable {
    case journey, reframe, compassion, vault, affirmations
}

/// Any practice that fills the middle ring.
@Model
final class PracticeLog {
    var date: Date = Date.now
    var kindRaw: String = PracticeKind.journey.rawValue
    var minutes: Double = 0

    init(kind: PracticeKind, minutes: Double, date: Date = .now) {
        self.kindRaw = kind.rawValue
        self.minutes = minutes
        self.date = date
    }

    var kind: PracticeKind { PracticeKind(rawValue: kindRaw) ?? .journey }
}

/// A monthly Rosenberg Self-Esteem Scale check. Score 0…30.
@Model
final class SelfWorthCheck {
    var date: Date = Date.now
    var answers: [Int] = []
    var score: Int = 0

    init(answers: [Int], date: Date = .now) {
        self.answers = answers
        self.score = Library.worthScore(answers)
        self.date = date
    }
}

// MARK: - Daily progress

struct DayStatus: Equatable {
    var morning = false
    var practice = false
    var evening = false
    var count: Int { [morning, practice, evening].filter { $0 }.count }
}

enum ProgressMath {
    static func status(on day: Date, checkIns: [CheckIn], practice: [PracticeLog]) -> DayStatus {
        let cal = Calendar.current
        var s = DayStatus()
        for c in checkIns where cal.isDate(c.date, inSameDayAs: day) {
            switch c.kind {
            case .morning: s.morning = true
            case .evening: s.evening = true
            case .moment: break
            }
        }
        s.practice = practice.contains { cal.isDate($0.date, inSameDayAs: day) }
        return s
    }

    /// Consecutive days (ending today, or yesterday if today is still open) with any activity.
    static func streak(checkIns: [CheckIn], practice: [PracticeLog]) -> Int {
        let cal = Calendar.current
        var days = Set<Date>()
        checkIns.forEach { days.insert(cal.startOfDay(for: $0.date)) }
        practice.forEach { days.insert(cal.startOfDay(for: $0.date)) }
        var day = cal.startOfDay(for: .now)
        if !days.contains(day) {
            guard let y = cal.date(byAdding: .day, value: -1, to: day) else { return 0 }
            day = y
        }
        var n = 0
        while days.contains(day) {
            n += 1
            guard let prev = cal.date(byAdding: .day, value: -1, to: day) else { break }
            day = prev
        }
        return n
    }

    static func activeDays(checkIns: [CheckIn], practice: [PracticeLog]) -> Set<Date> {
        let cal = Calendar.current
        var days = Set<Date>()
        checkIns.forEach { days.insert(cal.startOfDay(for: $0.date)) }
        practice.forEach { days.insert(cal.startOfDay(for: $0.date)) }
        return days
    }
}
