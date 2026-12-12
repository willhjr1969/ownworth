import SwiftUI
import WatchConnectivity
import WatchKit

@main
struct RiseWatchApp: App {
    @State private var sync = WatchSync.shared

    var body: some Scene {
        WindowGroup {
            WatchHome()
                .environment(sync)
                .onAppear { sync.activate() }
        }
    }
}

// MARK: - Colours & feelings (a compact copy of the iPhone app's)

enum W {
    static let coral = Color(red: 1, green: 0.478, blue: 0.349)
    static let gold = Color(red: 0.949, green: 0.757, blue: 0.306)
    static let sage = Color(red: 0.561, green: 0.722, blue: 0.635)
    static let evergreen = Color(red: 0.063, green: 0.188, blue: 0.165)
}

struct WatchQuadrant: Identifiable, Hashable {
    let id: String
    let title: String
    let colors: [Color]
    let words: [String]
}

let watchQuadrants: [WatchQuadrant] = [
    WatchQuadrant(id: "bright", title: "Bright", colors: [Color(red: 1, green: 0.82, blue: 0.48), Color(red: 1, green: 0.6, blue: 0.36)],
                  words: ["Proud", "Confident", "Joyful", "Inspired", "Excited", "Energized"]),
    WatchQuadrant(id: "settled", title: "Settled", colors: [Color(red: 0.66, green: 0.83, blue: 0.74), Color(red: 0.37, green: 0.61, blue: 0.52)],
                  words: ["Calm", "Content", "Grateful", "Secure", "Relieved", "Accepted"]),
    WatchQuadrant(id: "tense", title: "Tense", colors: [Color(red: 1, green: 0.54, blue: 0.42), Color(red: 0.85, green: 0.28, blue: 0.23)],
                  words: ["Anxious", "Overwhelmed", "Frustrated", "Insecure", "Jealous", "Stressed"]),
    WatchQuadrant(id: "low", title: "Low", colors: [Color(red: 0.55, green: 0.61, blue: 0.84), Color(red: 0.29, green: 0.35, blue: 0.6)],
                  words: ["Sad", "Lonely", "Discouraged", "Ashamed", "Drained", "Unworthy"])
]

// MARK: - Sync with iPhone

@MainActor
@Observable
final class WatchSync: NSObject, WCSessionDelegate {
    static let shared = WatchSync()

    var streak = UserDefaults.standard.integer(forKey: "streak")
    var affirmation = UserDefaults.standard.string(forKey: "affirmation") ?? "I can be a work in progress and still be worthy of respect."
    var rings: [Bool] = [false, false, false]

    func activate() {
        guard WCSession.isSupported() else { return }
        WCSession.default.delegate = self
        WCSession.default.activate()
    }

    /// Queued delivery: arrives on the iPhone even if it's out of reach right now.
    func send(feeling: String) {
        guard WCSession.isSupported() else { return }
        WCSession.default.transferUserInfo([
            "type": "checkin",
            "feeling": feeling,
            "time": Date.now.timeIntervalSince1970
        ])
        rings = rings // checking in doesn't close a ring on its own; the phone decides.
    }

    private func apply(_ context: [String: Any]) {
        let day = context["day"] as? Double ?? 0
        let isToday = Calendar.current.isDateInToday(Date(timeIntervalSince1970: day))
        streak = context["streak"] as? Int ?? streak
        if let a = context["affirmation"] as? String { affirmation = a }
        rings = isToday
            ? [context["morning"] as? Bool ?? false, context["practice"] as? Bool ?? false, context["evening"] as? Bool ?? false]
            : [false, false, false]
        UserDefaults.standard.set(streak, forKey: "streak")
        UserDefaults.standard.set(affirmation, forKey: "affirmation")
    }

    nonisolated func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        let context = session.receivedApplicationContext
        Task { @MainActor in self.apply(context) }
    }

    nonisolated func session(_ session: WCSession, didReceiveApplicationContext applicationContext: [String: Any]) {
        Task { @MainActor in self.apply(applicationContext) }
    }
}

// MARK: - Screens

struct WatchHome: View {
    @Environment(WatchSync.self) private var sync

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    HStack(spacing: 10) {
                        MiniRings(rings: sync.rings)
                        VStack(alignment: .leading) {
                            Text("\(sync.streak)")
                                .font(.system(.title, design: .serif, weight: .semibold))
                            Text("day streak").font(.caption2).foregroundStyle(.secondary)
                        }
                    }
                    NavigationLink {
                        QuadrantPicker()
                    } label: {
                        Label("Check in", systemImage: "heart.text.square.fill")
                            .font(.headline)
                    }
                    .tint(W.coral)

                    Text(sync.affirmation)
                        .font(.system(.body, design: .serif))
                        .padding(.top, 4)
                }
            }
            .navigationTitle("Ownworth")
            .containerBackground(W.evergreen.gradient, for: .navigation)
        }
    }
}

struct MiniRings: View {
    let rings: [Bool]
    var body: some View {
        ZStack {
            ring(0, W.gold)
            ring(1, W.sage)
            ring(2, W.coral)
        }
        .frame(width: 44, height: 44)
    }
    private func ring(_ i: Int, _ c: Color) -> some View {
        ZStack {
            Circle().stroke(c.opacity(0.25), lineWidth: 5)
            Circle().trim(from: 0, to: rings.indices.contains(i) && rings[i] ? 1 : 0.001)
                .stroke(c, style: StrokeStyle(lineWidth: 5, lineCap: .round))
                .rotationEffect(.degrees(-90))
        }
        .padding(CGFloat(i) * 7)
    }
}

struct QuadrantPicker: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 8) {
                Text("How are you, really?")
                    .font(.system(.headline, design: .serif))
                ForEach(watchQuadrants) { q in
                    NavigationLink {
                        WordPicker(quadrant: q)
                    } label: {
                        Text(LocalizedStringKey(q.title))
                            .font(.headline)
                            .frame(maxWidth: .infinity, minHeight: 44)
                    }
                    .background(LinearGradient(colors: q.colors, startPoint: .topLeading, endPoint: .bottomTrailing),
                                in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .buttonStyle(.plain)
                }
            }
        }
    }
}

struct WordPicker: View {
    let quadrant: WatchQuadrant
    @Environment(WatchSync.self) private var sync
    @State private var done: String?

    var body: some View {
        Group {
            if let done {
                VStack(spacing: 10) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 44))
                        .foregroundStyle(LinearGradient(colors: quadrant.colors, startPoint: .top, endPoint: .bottom))
                    Text("Checked in").font(.system(.title3, design: .serif, weight: .semibold))
                    Text("You named it: \(NSLocalizedString(done, comment: "").lowercased()). It's saved to your iPhone journal.")
                        .font(.caption)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.secondary)
                }
            } else {
                List(quadrant.words, id: \.self) { word in
                    Button(LocalizedStringKey(word)) {
                        sync.send(feeling: word)
                        WKInterfaceDevice.current().play(.success)
                        done = word
                    }
                }
            }
        }
        .navigationTitle(LocalizedStringKey(quadrant.title))
    }
}
