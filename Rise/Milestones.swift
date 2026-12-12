import SwiftUI
import SwiftData
import StoreKit

struct Milestone: Identifiable, Hashable {
    let id: String
    let title: String
    let detail: String
    let symbol: String
    let achieved: Bool
}

enum Milestones {
    /// The longest run of consecutive active days, ever.
    static func longestStreak(checkIns: [CheckIn], practice: [PracticeLog]) -> Int {
        let cal = Calendar.current
        let days = ProgressMath.activeDays(checkIns: checkIns, practice: practice).sorted()
        var best = 0, run = 0
        var previous: Date?
        for d in days {
            if let p = previous, let next = cal.date(byAdding: .day, value: 1, to: p), cal.isDate(next, inSameDayAs: d) {
                run += 1
            } else {
                run = 1
            }
            best = max(best, run)
            previous = d
        }
        return best
    }

    static func all(checkIns: [CheckIn], practice: [PracticeLog], reframes: [Reframe], vault: [VaultItem],
                    steps: [JourneyStep], checks: [SelfWorthCheck]) -> [Milestone] {
        let longest = longestStreak(checkIns: checkIns, practice: practice)
        let days = ProgressMath.activeDays(checkIns: checkIns, practice: practice)
        let fullDay = days.contains { ProgressMath.status(on: $0, checkIns: checkIns, practice: practice).count == 3 }
        let completedJourney = Library.journeys.contains { j in
            Set(steps.filter { $0.journeyID == j.id }.map(\.day)).count == j.days.count
        }
        let breaks = practice.filter { $0.kind == .compassion }.count
        let morningCount = checkIns.filter { $0.kind == .morning }.count

        return [
            Milestone(id: "first", title: "First step", detail: "Your first check-in", symbol: "sparkle", achieved: !checkIns.isEmpty),
            Milestone(id: "fullday", title: "Rose fully", detail: "Closed all three rings in a day", symbol: "circle.circle", achieved: fullDay),
            Milestone(id: "streak3", title: "Three in a row", detail: "A 3-day streak", symbol: "flame", achieved: longest >= 3),
            Milestone(id: "streak7", title: "A whole week", detail: "A 7-day streak", symbol: "flame.fill", achieved: longest >= 7),
            Milestone(id: "streak30", title: "A new habit", detail: "A 30-day streak", symbol: "medal", achieved: longest >= 30),
            Milestone(id: "mornings10", title: "Intentional", detail: "10 morning intentions", symbol: "sunrise", achieved: morningCount >= 10),
            Milestone(id: "reframe1", title: "Talked back", detail: "Your first reframe", symbol: "arrow.triangle.2.circlepath", achieved: !reframes.isEmpty),
            Milestone(id: "reframe10", title: "Fair witness", detail: "10 reframes", symbol: "scalemass", achieved: reframes.count >= 10),
            Milestone(id: "vault10", title: "Evidence", detail: "10 items in your Worth Vault", symbol: "lock.shield", achieved: vault.count >= 10),
            Milestone(id: "breaks5", title: "Kind pause", detail: "5 self-compassion breaks", symbol: "heart", achieved: breaks >= 5),
            Milestone(id: "journey", title: "Journey's end", detail: "Finished a whole journey", symbol: "map", achieved: completedJourney),
            Milestone(id: "worth2", title: "Measured growth", detail: "Two self-worth checks", symbol: "chart.line.uptrend.xyaxis", achieved: checks.count >= 2)
        ]
    }
}

struct MilestonesCard: View {
    let milestones: [Milestone]

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("Milestones").font(.serif(.title3))
                Spacer()
                Text("\(milestones.filter(\.achieved).count) of \(milestones.count)")
                    .font(.subheadline.weight(.semibold)).foregroundStyle(Theme.mute)
            }
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 4), spacing: 14) {
                ForEach(milestones) { m in
                    VStack(spacing: 6) {
                        Image(systemName: m.symbol)
                            .font(.title3)
                            .foregroundStyle(m.achieved ? Color.white : Theme.mute)
                            .frame(width: 52, height: 52)
                            .background(
                                m.achieved
                                    ? AnyShapeStyle(LinearGradient(colors: [Theme.coral, Theme.gold], startPoint: .bottomLeading, endPoint: .topTrailing))
                                    : AnyShapeStyle(Theme.raised),
                                in: Circle())
                        Text(L(m.title))
                            .font(.caption2.weight(.semibold))
                            .multilineTextAlignment(.center)
                            .foregroundStyle(m.achieved ? Theme.ink : Theme.mute)
                            .lineLimit(2)
                    }
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("\(m.title): \(m.detail). \(m.achieved ? "Achieved" : "Not yet")")
                }
            }
        }
        .card()
    }
}

/// Full-screen celebration for a newly earned milestone.
struct MilestoneCelebration: View {
    let milestone: Milestone
    @Environment(\.dismiss) private var dismiss
    @Environment(\.requestReview) private var requestReview
    @Query private var checkIns: [CheckIn]

    var body: some View {
        ZStack {
            SkyView(date: .now, glow: 1).ignoresSafeArea()
            Color.black.opacity(0.3).ignoresSafeArea()
            Confetti().ignoresSafeArea().allowsHitTesting(false)
            VStack(spacing: 18) {
                Spacer()
                Image(systemName: milestone.symbol)
                    .font(.system(size: 46))
                    .foregroundStyle(.white)
                    .frame(width: 120, height: 120)
                    .background(LinearGradient(colors: [Theme.coral, Theme.gold], startPoint: .bottomLeading, endPoint: .topTrailing), in: Circle())
                    .shadow(color: Theme.coral.opacity(0.6), radius: 30)
                    .phaseAnimator([0.85, 1.0]) { v, s in v.scaleEffect(s) } animation: { _ in .spring(response: 0.6, dampingFraction: 0.5) }
                Text("Milestone").font(.subheadline.weight(.semibold)).foregroundStyle(.white.opacity(0.8))
                Text(L(milestone.title)).font(.serif(.largeTitle)).foregroundStyle(.white)
                Text(L(milestone.detail)).font(.serif(.title3, weight: .regular)).foregroundStyle(.white.opacity(0.9))
                Spacer()
                Button("Keep rising") {
                    let days = Set(checkIns.map { Calendar.current.startOfDay(for: $0.date) }).count
                    let ask = milestone.id != "first" && ReviewPolicy.shouldAsk(activeDays: days)
                    dismiss()
                    if ask {
                        Task {
                            try? await Task.sleep(for: .seconds(1.2))
                            requestReview()
                        }
                    }
                }
                    .buttonStyle(PrimaryButtonStyle(color: .white, textColor: Theme.evergreen))
                    .padding(.horizontal, 32)
                    .padding(.bottom, 24)
            }
            .multilineTextAlignment(.center)
            .padding(.horizontal, 24)
        }
        .sensoryFeedback(.success, trigger: milestone.id)
    }
}

struct Confetti: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var start = Date.now
    private let colors: [Color] = [Theme.coral, Theme.gold, Theme.sage, .white, Theme.dusk]

    var body: some View {
        TimelineView(.animation(paused: reduceMotion)) { ctx in
            Canvas { gc, size in
                let t = ctx.date.timeIntervalSince(start)
                guard t < 6 else { return }
                var seed: UInt64 = 7
                func rnd() -> Double {
                    seed = seed &* 6364136223846793005 &+ 1442695040888963407
                    return Double(seed >> 33) / Double(UInt32.max >> 1)
                }
                for i in 0..<90 {
                    let x0 = rnd() * size.width
                    let speed = 120 + rnd() * 180
                    let delay = rnd() * 1.2
                    let sway = 20 + rnd() * 30
                    let tt = max(0, t - delay)
                    let y = -20 + tt * speed
                    guard y < size.height + 20 else { continue }
                    let x = x0 + sin(tt * 3 + Double(i)) * sway
                    let w = 6 + rnd() * 6, h = 10 + rnd() * 6
                    var piece = gc
                    piece.translateBy(x: x, y: y)
                    piece.rotate(by: .radians(tt * (2 + rnd() * 4)))
                    piece.opacity = max(0, 1 - t / 6)
                    piece.fill(Path(roundedRect: CGRect(x: -w / 2, y: -h / 2, width: w, height: h), cornerRadius: 2),
                               with: .color(colors[i % colors.count]))
                }
            }
        }
    }
}
