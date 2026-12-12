import SwiftUI
import SwiftData

struct ToolsView: View {
    @Query private var vault: [VaultItem]
    @Query private var reframes: [Reframe]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    Text("Reach for these when you need them. Each one takes a few minutes.")
                        .foregroundStyle(Theme.mute)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    NavigationLink { ReframeFlow() } label: {
                        tool("Reframe a harsh thought", "A guided thought record from CBT. Catch it, name the trap, find a fairer view.",
                             symbol: "arrow.triangle.2.circlepath", colors: [Color(hex: 0x72453B), Color(hex: 0x271B1D)],
                             footnote: reframes.isEmpty ? nil : L("%lld saved", reframes.count))
                    }
                    NavigationLink { CompassionBreakView() } label: {
                        tool("Self-compassion break", "Breathe with the light while you move through three kind steps.",
                             symbol: "heart", colors: [Color(hex: 0x784936), Color(hex: 0x2C1A17)], footnote: nil)
                    }
                    NavigationLink { WorthVaultView() } label: {
                        tool("Worth Vault", "Evidence for the days you forget: wins, kind words, strengths.",
                             symbol: "lock.shield", colors: [Color(hex: 0x535A57), Color(hex: 0x1F2422)],
                             footnote: vault.isEmpty ? nil : L("%lld saved", vault.count))
                    }
                    NavigationLink { AffirmationLibraryView() } label: {
                        tool("Affirmations", "Eight collections, each written to be believable on an ordinary day.",
                             symbol: "sun.max", colors: [Color(hex: 0xE8D3A2), Color(hex: 0xA9864E)], footnote: nil)
                    }
                }
                .padding(16)
            }
            .background(Theme.canvas)
            .navigationTitle("Tools")
        }
    }

    private func tool(_ title: String, _ detail: String, symbol: String, colors: [Color], footnote: String?) -> some View {
        HStack(alignment: .top, spacing: 16) {
            Image(systemName: symbol)
                .font(.title2)
                .foregroundStyle(.white)
                .frame(width: 58, height: 58)
                .background(LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing),
                            in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            VStack(alignment: .leading, spacing: 4) {
                Text(L(title)).font(.headline).foregroundStyle(Theme.ink)
                Text(L(detail)).font(.subheadline).foregroundStyle(Theme.mute).multilineTextAlignment(.leading)
                if let footnote {
                    Text(footnote).font(.caption.weight(.semibold)).foregroundStyle(Theme.accentInk)
                }
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right").foregroundStyle(Theme.mute).padding(.top, 4)
        }
        .card(padding: 16)
    }
}

// MARK: - Reframe (thought record)

struct ReframeFlow: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Reframe.date, order: .reverse) private var history: [Reframe]

    @State private var page = 0
    @State private var situation = ""
    @State private var thought = ""
    @State private var before = 70.0
    @State private var trap: ThinkingTrap?
    @State private var balanced = ""
    @State private var after = 40.0
    @State private var saved = 0

    private let pageCount = 6

    var body: some View {
        VStack(spacing: 0) {
            ProgressView(value: Double(page + 1), total: Double(pageCount))
                .tint(Theme.coral)
                .padding(.horizontal, 20)
                .padding(.top, 8)

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    switch page {
                    case 0:
                        heading("What happened?", "Just the facts, like a camera would record it.")
                        field("I stumbled during my presentation", $situation)
                    case 1:
                        heading("What did your inner critic say?", "Write it word for word, however harsh.")
                        field("I'm terrible at this and everyone noticed", $thought)
                    case 2:
                        heading("How much do you believe it?", "Right now, from 0 to 100%.")
                        beliefSlider($before)
                    case 3:
                        heading("Which thinking trap is it?", "Pick the one that fits best.")
                        ForEach(Library.traps) { t in
                            Button { trap = t } label: {
                                VStack(alignment: .leading, spacing: 4) {
                                    HStack {
                                        Text(t.name).font(.headline)
                                        Spacer()
                                        if trap == t { Image(systemName: "checkmark.circle.fill").foregroundStyle(Theme.coral) }
                                    }
                                    Text(t.sounds).font(.subheadline).foregroundStyle(Theme.mute)
                                }
                                .foregroundStyle(Theme.ink)
                                .card(padding: 14)
                                .overlay(RoundedRectangle(cornerRadius: 26, style: .continuous)
                                    .strokeBorder(trap == t ? Theme.coral : .clear, lineWidth: 2))
                            }
                            .buttonStyle(.plain)
                        }
                    case 4:
                        heading("Write a fairer version", trap?.question ?? "What would a kind, honest friend say?")
                        Text("“\(thought)”")
                            .font(.serif(.body, weight: .regular))
                            .strikethrough(true, color: Theme.mute)
                            .foregroundStyle(Theme.mute)
                        field("I lost my place once and recovered. Most people remember the content, not the pause.", $balanced)
                    default:
                        heading("Now, how much do you believe the original thought?", "No pressure for it to drop to zero.")
                        Text("“\(thought)”").font(.serif(.body, weight: .regular)).foregroundStyle(Theme.mute)
                        beliefSlider($after)
                        if after < before {
                            Label("Down \(Int(before - after)) points. That's real movement.", systemImage: "arrow.down.right")
                                .font(.headline)
                                .foregroundStyle(Theme.accentInk)
                        }
                    }
                }
                .padding(20)
                .animation(.easeInOut, value: page)
            }
            .scrollDismissesKeyboard(.interactively)

            HStack(spacing: 12) {
                if page > 0 {
                    Button("Back") { page -= 1 }.buttonStyle(SecondaryButtonStyle())
                }
                Button(L(page == pageCount - 1 ? "Save reframe" : "Next")) {
                    if page == pageCount - 1 { save() } else { page += 1 }
                }
                .buttonStyle(PrimaryButtonStyle())
                .disabled(!canContinue)
            }
            .padding(20)
        }
        .background(Theme.canvas)
        .navigationTitle("Reframe")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if !history.isEmpty {
                NavigationLink { ReframeHistoryView() } label: { Image(systemName: "clock.arrow.circlepath") }
                    .accessibilityLabel("Saved reframes")
            }
        }
        .sensoryFeedback(.success, trigger: saved)
        .sheet(isPresented: $showSupport, onDismiss: { dismiss() }) { SupportView() }
    }

    private var canContinue: Bool {
        switch page {
        case 0: !situation.trimmingCharacters(in: .whitespaces).isEmpty
        case 1: !thought.trimmingCharacters(in: .whitespaces).isEmpty
        case 3: trap != nil
        case 4: !balanced.trimmingCharacters(in: .whitespaces).isEmpty
        default: true
        }
    }

    private func heading(_ title: String, _ sub: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(L(title)).font(.serif(.title))
            Text(L(sub)).foregroundStyle(Theme.mute)
        }
    }

    private func field(_ placeholder: String, _ text: Binding<String>) -> some View {
        TextField(L(placeholder), text: text, axis: .vertical)
            .lineLimit(3...8)
            .padding(14)
            .background(Theme.surface, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private func beliefSlider(_ value: Binding<Double>) -> some View {
        VStack(spacing: 8) {
            Text("\(Int(value.wrappedValue))%")
                .font(.system(size: 56, weight: .semibold, design: .serif))
                .contentTransition(.numericText())
                .frame(maxWidth: .infinity)
            Slider(value: value, in: 0...100, step: 5).tint(Theme.coral)
        }
        .card()
    }

    @State private var showSupport = false

    private func save() {
        if Safety.needsSupport([situation, thought, balanced]) {
            showSupport = true
            Encourager.shared.suppress()
        }
        context.insert(Reframe(situation: situation, thought: thought, trap: trap?.name ?? "",
                               balanced: balanced, beliefBefore: Int(before), beliefAfter: Int(after)))
        context.insert(PracticeLog(kind: .reframe, minutes: 4))
        try? context.save()
        saved += 1
        if !showSupport {
            dismiss()
            Encourager.shared.celebrate()
        }
    }
}

struct ReframeHistoryView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \Reframe.date, order: .reverse) private var items: [Reframe]

    var body: some View {
        List {
            ForEach(items) { r in
                VStack(alignment: .leading, spacing: 6) {
                    Text("\(r.date.formatted(date: .abbreviated, time: .omitted)) · \(r.trap)")
                        .font(.caption).foregroundStyle(Theme.mute)
                    Text(r.thought).strikethrough().foregroundStyle(Theme.mute)
                    Text(r.balanced).font(.body.weight(.medium))
                    Text("Belief \(r.beliefBefore)% → \(r.beliefAfter)%")
                        .font(.caption.weight(.semibold)).foregroundStyle(Theme.accentInk)
                }
                .padding(.vertical, 4)
            }
            .onDelete { idx in
                for i in idx { context.delete(items[i]) }
                try? context.save()
            }
        }
        .navigationTitle("Saved reframes")
    }
}

// MARK: - Self-compassion break

struct CompassionBreakView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var minutes = 3
    @State private var running = false
    @State private var startedAt: Date?
    @State private var elapsedBefore: TimeInterval = 0
    @State private var finished = false
    @State private var sessionStart: Date?

    private let steps = [
        ("Notice", "“This is a moment of difficulty. It hurts right now.”"),
        ("Connect", "“Struggle is part of being human. Others feel this too.”"),
        ("Offer", "“May I be kind to myself. May I give myself what I need.”")
    ]

    private var total: TimeInterval { Double(minutes) * 60 }

    private func elapsed(at date: Date) -> TimeInterval {
        elapsedBefore + (running ? date.timeIntervalSince(startedAt ?? date) : 0)
    }

    var body: some View {
        ZStack {
            SkyView(date: .now, glow: 0.8).ignoresSafeArea()
            Color.black.opacity(0.35).ignoresSafeArea()

            TimelineView(.animation(minimumInterval: 1 / 30, paused: !running)) { ctx in
                let e = min(elapsed(at: ctx.date), total)
                let stepIndex = min(Int(e / (total / 3)), 2)
                let breath = breathScale(e)
                VStack(spacing: 26) {
                    Spacer()
                    ZStack {
                        Circle()
                            .fill(RadialGradient(colors: [Color(hex: 0xFFD2BF), Theme.coral.opacity(0.0)], center: .center, startRadius: 10, endRadius: 170))
                            .frame(width: 340, height: 340)
                            .scaleEffect(reduceMotion ? 1 : breath * 1.05)
                        Circle()
                            .fill(LinearGradient(colors: [Color(hex: 0xFFC2A1), Theme.coral], startPoint: .top, endPoint: .bottom))
                            .frame(width: 170, height: 170)
                            .scaleEffect(reduceMotion ? 1 : breath)
                        Text(timeString(total - e))
                            .font(.system(size: 34, weight: .semibold, design: .serif))
                            .monospacedDigit()
                            .foregroundStyle(.white)
                    }
                    .sensoryFeedback(.impact(weight: .light), trigger: stepIndex)

                    VStack(spacing: 10) {
                        if finished {
                            Text("Well done").font(.serif(.title)).foregroundStyle(.white)
                            Text("Take that kindness with you.").foregroundStyle(.white.opacity(0.85))
                        } else if running || e > 0 {
                            Text(L(steps[stepIndex].0)).font(.serif(.title)).foregroundStyle(.white)
                            Text(L(steps[stepIndex].1))
                                .font(.serif(.title3, weight: .regular))
                                .multilineTextAlignment(.center)
                                .foregroundStyle(.white.opacity(0.9))
                            Text(L(isInhale(e) ? "Breathe in" : "Breathe out"))
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(.white.opacity(0.7))
                                .padding(.top, 4)
                        } else {
                            Text("Self-compassion break").font(.serif(.title)).foregroundStyle(.white)
                            Text("A short self-compassion exercise. Place a hand on your heart and follow the light.")
                                .multilineTextAlignment(.center)
                                .foregroundStyle(.white.opacity(0.85))
                        }
                    }
                    .padding(.horizontal, 28)
                    .frame(minHeight: 150, alignment: .top)

                    Spacer()
                }
            }

            VStack {
                Spacer()
                if !running && !finished && elapsedBefore == 0 {
                    Picker("Length", selection: $minutes) {
                        Text("1 min").tag(1)
                        Text("3 min").tag(3)
                        Text("5 min").tag(5)
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal, 40)
                }
                Button(L(finished ? "Again" : running ? "Pause" : (elapsedBefore > 0 ? "Resume" : "Begin"))) { toggle() }
                    .buttonStyle(PrimaryButtonStyle(color: .white, textColor: Theme.evergreen))
                    .padding(.horizontal, 40)
                    .padding(.bottom, 30)
            }
        }
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.hidden, for: .navigationBar)
        .task(id: running) {
            guard running else { return }
            let remaining = total - elapsed(at: .now)
            try? await Task.sleep(for: .seconds(max(remaining, 0)))
            if !Task.isCancelled && running { finish() }
        }
        .onDisappear { if running { pause() } }
    }

    private func breathScale(_ e: TimeInterval) -> CGFloat {
        // 4 s in, 6 s out.
        let t = e.truncatingRemainder(dividingBy: 10)
        if t < 4 { return 0.72 + 0.28 * CGFloat(t / 4) }
        return 1.0 - 0.28 * CGFloat((t - 4) / 6)
    }

    private func isInhale(_ e: TimeInterval) -> Bool { e.truncatingRemainder(dividingBy: 10) < 4 }

    private func timeString(_ s: TimeInterval) -> String {
        let v = max(Int(s.rounded(.up)), 0)
        return String(format: "%d:%02d", v / 60, v % 60)
    }

    private func toggle() {
        if finished {
            finished = false
            elapsedBefore = 0
            sessionStart = nil
        }
        if running { pause() } else {
            if sessionStart == nil { sessionStart = .now }
            startedAt = .now
            running = true
        }
    }

    private func pause() {
        elapsedBefore = elapsed(at: .now)
        running = false
    }

    private func finish() {
        running = false
        elapsedBefore = total
        finished = true
        let mins = Double(minutes)
        context.insert(PracticeLog(kind: .compassion, minutes: mins))
        try? context.save()
        if let start = sessionStart {
            Task { await HealthSync.logMindful(start: start, end: .now) }
        }
        Encourager.shared.celebrate()
    }
}
