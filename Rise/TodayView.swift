import SwiftUI
import SwiftData

struct TodayView: View {
    @Environment(\.modelContext) private var context
    @Environment(Store.self) private var store
    @Query(sort: \CheckIn.date, order: .reverse) private var checkIns: [CheckIn]
    @Query(sort: \PracticeLog.date, order: .reverse) private var practice: [PracticeLog]
    @Query(sort: \JourneyStep.date, order: .reverse) private var steps: [JourneyStep]
    @Query private var reframes: [Reframe]
    @Query private var vault: [VaultItem]
    @Query(sort: \SelfWorthCheck.date) private var worthChecks: [SelfWorthCheck]
    @AppStorage("seenMilestones") private var seenMilestones = ""
    @AppStorage("name") private var name = ""
    @AppStorage("focus") private var focusRaw = ""

    @State private var sheet: TodaySheet?

    enum TodaySheet: Identifiable {
        case morning, evening, moment(prompt: String?), settings, affirmations, journal, worth, milestone(Milestone)
        var id: String {
            switch self {
            case .morning: "morning"
            case .evening: "evening"
            case .moment(let p): "moment-\(p ?? "")"
            case .settings: "settings"
            case .affirmations: "affirmations"
            case .journal: "journal"
            case .worth: "worth"
            case .milestone(let m): "milestone-\(m.id)"
            }
        }
    }

    private var status: DayStatus { ProgressMath.status(on: .now, checkIns: checkIns, practice: practice) }
    private var streak: Int { ProgressMath.streak(checkIns: checkIns, practice: practice) }
    private var morningEntry: CheckIn? { checkIns.first { $0.kind == .morning && Calendar.current.isDateInToday($0.date) } }
    private var eveningEntry: CheckIn? { checkIns.first { $0.kind == .evening && Calendar.current.isDateInToday($0.date) } }

    private var worthDue: Bool {
        guard checkIns.count >= 3 else { return false }
        guard let last = worthChecks.last else { return true }
        return Date.now.timeIntervalSince(last.date) > 28 * 86_400
    }

    private var morningDetail: String {
        guard let entry = morningEntry else { return L("Set an intention") }
        if let word = entry.intentionValue { return L("Today: %@", tr(word)) }
        return L("Intention set")
    }

    private var eveningDetail: String {
        guard let entry = eveningEntry else { return L("Reflect on today") }
        if let feeling = entry.feeling { return L("Felt %@", tr(feeling).lowercased()) }
        return L("Reflected")
    }

    /// The journey to continue: the most recent one in progress, else the one picked in onboarding.
    private var currentJourney: (Journey, Int)? {
        let candidates: [String] = {
            var ids: [String] = []
            for s in steps where !ids.contains(s.journeyID) { ids.append(s.journeyID) }
            let focusIDs = focusRaw.split(separator: ",").compactMap { f in Library.focusAreas.first { $0.id == f }?.journeyID }
            return ids + focusIDs + ["foundations"]
        }()
        for id in candidates {
            guard let j = Library.journey(id) else { continue }
            let done = Set(steps.filter { $0.journeyID == id }.map(\.day))
            if let next = j.days.first(where: { !done.contains($0.number) }),
               j.isFree || store.hasPlus || next.number == 1 {
                return (j, next.number)
            }
        }
        return nil
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    hero
                    ringsCard
                        .padding(.top, -64)
                    ritualCards
                    if let current = currentJourney {
                        journeyCard(current.0, day: current.1)
                    }
                    if worthDue { worthCard }
                    promptCard
                    affirmationCard
                    momentButton
                    Text("Ownworth is a self-reflection tool, not therapy or medical care. In a crisis in the US, call or text 988.")
                        .font(.footnote)
                        .foregroundStyle(Theme.mute)
                        .padding(.horizontal, 24)
                        .padding(.vertical, 8)
                }
                .padding(.bottom, 24)
            }
            .ignoresSafeArea(edges: .top)
            .background(Theme.canvas)
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: Journey.self) { JourneyDetailView(journey: $0) }
            .sheet(item: $sheet) { s in
                switch s {
                case .morning: MorningView()
                case .evening: CheckInFlow(kind: .evening, prompt: nil)
                case .moment(let p): CheckInFlow(kind: .moment, prompt: p)
                case .settings: SettingsView()
                case .affirmations: NavigationStack { AffirmationLibraryView() }
                case .journal: NavigationStack { HistoryView() }
                case .worth: SelfWorthCheckView()
                case .milestone(let m): MilestoneCelebration(milestone: m)
                }
            }
            .task(id: "\(checkIns.count)-\(practice.count)-\(reframes.count)-\(vault.count)-\(steps.count)-\(worthChecks.count)") {
                WidgetBridge.update(streak: streak, status: status, name: name)
                checkMilestones()
            }
            .onChange(of: sheet == nil) { _, closed in
                if closed {
                    Task {
                        try? await Task.sleep(for: .seconds(0.6))
                        checkMilestones()
                    }
                }
            }
        }
    }

    // MARK: Hero

    private var hero: some View {
        TimelineView(.periodic(from: .now, by: 60)) { ctx in
            let phase = DayPhase(ctx.date)
            ZStack(alignment: .topLeading) {
                SkyView(date: ctx.date, glow: min(Double(streak) / 14, 1))
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text(ctx.date.formatted(.dateTime.weekday(.wide).month(.wide).day()))
                            .font(.subheadline.weight(.semibold))
                        Spacer()
                        Button { sheet = .journal } label: {
                            Image(systemName: "book.closed")
                                .font(.title3)
                                .frame(width: 44, height: 44)
                        }
                        .accessibilityLabel("Journal")
                        Button { sheet = .settings } label: {
                            Image(systemName: "person.crop.circle")
                                .font(.title2)
                                .frame(width: 44, height: 44)
                        }
                        .accessibilityLabel("Settings")
                    }
                    Text(verbatim: name.isEmpty ? "\(phase.greeting)." : "\(phase.greeting), \(name).")
                        .font(.serif(.largeTitle))
                    if streak > 0 {
                        Label("\(streak)-day streak", systemImage: "flame")
                            .font(.subheadline.weight(.semibold))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(.ultraThinMaterial, in: Capsule())
                            .padding(.top, 4)
                    }
                }
                .foregroundStyle(phase.lightText ? Color.white : Theme.evergreen)
                .padding(.horizontal, 20)
                .padding(.top, 62)
            }
        }
        .frame(height: 400)
    }

    private var ringsCard: some View {
        HStack(spacing: 18) {
            DayRings(morning: status.morning, practice: status.practice, evening: status.evening)
            VStack(alignment: .leading, spacing: 8) {
                Text(L(status.count == 3 ? "You showed up today." : "Your day so far"))
                    .font(.serif(.title3))
                ringLegend("Intention", status.morning, Theme.gold)
                ringLegend("Practice", status.practice, Theme.sage)
                ringLegend("Reflection", status.evening, Theme.coral)
            }
            Spacer(minLength: 0)
        }
        .card()
        .padding(.horizontal, 16)
    }

    private func ringLegend(_ title: String, _ done: Bool, _ color: Color) -> some View {
        HStack(spacing: 8) {
            Circle().fill(color).frame(width: 9, height: 9)
            Text(L(title)).font(.subheadline)
            if done { Image(systemName: "checkmark").font(.caption.weight(.bold)).foregroundStyle(color) }
        }
    }

    // MARK: Rituals

    private var ritualCards: some View {
        HStack(spacing: 12) {
            ritualTile(
                title: "Morning",
                symbol: "sunrise.fill",
                color: Theme.gold,
                detail: morningDetail,
                done: morningEntry != nil
            ) { sheet = .morning }
            ritualTile(
                title: "Evening",
                symbol: "moon.stars.fill",
                color: Theme.coral,
                detail: eveningDetail,
                done: eveningEntry != nil
            ) { sheet = .evening }
        }
        .padding(.horizontal, 16)
    }

    private func ritualTile(title: String, symbol: String, color: Color, detail: String, done: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Image(systemName: symbol).font(.title2).foregroundStyle(color)
                    Spacer()
                    Image(systemName: done ? "checkmark.circle.fill" : "plus.circle")
                        .font(.title3)
                        .foregroundStyle(done ? color : Theme.mute)
                }
                Text(L(title)).font(.serif(.title3))
                Text(detail).font(.subheadline).foregroundStyle(Theme.mute).lineLimit(1)
            }
            .card(padding: 16)
        }
        .buttonStyle(.plain)
    }

    private func journeyCard(_ journey: Journey, day: Int) -> some View {
        NavigationLink(value: journey) {
            HStack(spacing: 16) {
                Image(systemName: journey.symbol)
                    .font(.title2)
                    .foregroundStyle(.white)
                    .frame(width: 56, height: 56)
                    .background(journey.gradient, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                VStack(alignment: .leading, spacing: 3) {
                    Text("Continue your journey").font(.caption.weight(.semibold)).foregroundStyle(Theme.accentInk)
                    Text(journey.title).font(.headline).foregroundStyle(Theme.ink)
                    Text("Day \(day) of \(journey.days.count) · \(journey.days[day - 1].title)")
                        .font(.subheadline).foregroundStyle(Theme.mute).lineLimit(1)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").foregroundStyle(Theme.mute)
            }
            .card(padding: 16)
        }
        .buttonStyle(.plain)
        .padding(.horizontal, 16)
    }

    private var promptCard: some View {
        let prompt = Library.promptOfTheDay()
        return VStack(alignment: .leading, spacing: 12) {
            Label("Today's question", systemImage: "questionmark.bubble")
                .font(.caption.weight(.semibold))
                .foregroundStyle(Theme.accentInk)
            Text(prompt).font(.serif(.title3, weight: .regular))
            Button("Write about it") { sheet = .moment(prompt: prompt) }
                .buttonStyle(SecondaryButtonStyle())
        }
        .card()
        .padding(.horizontal, 16)
    }

    private var affirmationCard: some View {
        let line = Library.affirmationOfTheDay()
        return VStack(alignment: .leading, spacing: 12) {
            Label("Affirmation of the day", systemImage: "sun.max")
                .font(.caption.weight(.semibold))
                .foregroundStyle(Theme.ivory.opacity(0.85))
            Text(line)
                .font(.serif(.title2, weight: .regular))
                .foregroundStyle(.white)
                .fixedSize(horizontal: false, vertical: true)
            HStack {
                ShareLink(item: AffirmationCardItem(line: line), preview: SharePreview(line)) {
                    Label("Share card", systemImage: "square.and.arrow.up")
                }
                Spacer()
                Button("More affirmations") { sheet = .affirmations }
            }
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(.white)
        }
        .padding(22)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            LinearGradient(colors: [Color(hex: 0x2C3632), Theme.evergreen], startPoint: .topLeading, endPoint: .bottomTrailing),
            in: RoundedRectangle(cornerRadius: 26, style: .continuous))
        .padding(.horizontal, 16)
    }

    private var worthCard: some View {
        Button { sheet = .worth } label: {
            HStack(spacing: 16) {
                Image(systemName: "chart.line.uptrend.xyaxis")
                    .font(.title2)
                    .foregroundStyle(.white)
                    .frame(width: 56, height: 56)
                    .background(LinearGradient(colors: [Theme.sage, Theme.pine], startPoint: .topLeading, endPoint: .bottomTrailing),
                                in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                VStack(alignment: .leading, spacing: 3) {
                    Text("Monthly self-worth check").font(.headline).foregroundStyle(Theme.ink)
                    Text(L(worthChecks.isEmpty ? "Two minutes to set your starting point" : "See how your self-view has changed"))
                        .font(.subheadline).foregroundStyle(Theme.mute)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").foregroundStyle(Theme.mute)
            }
            .card(padding: 16)
        }
        .buttonStyle(.plain)
        .padding(.horizontal, 16)
    }

    private func checkMilestones() {
        // Never celebrate over another screen, or right after an entry that suggested distress.
        guard sheet == nil else { return }
        if let last = checkIns.first, Date.now.timeIntervalSince(last.date) < 1800,
           Safety.needsSupport([last.note] + last.wins) { return }
        let all = Milestones.all(checkIns: checkIns, practice: practice, reframes: reframes,
                                 vault: vault, steps: steps, checks: worthChecks)
        let achieved = all.filter(\.achieved)
        var seen = Set(seenMilestones.split(separator: ",").map(String.init))
        let fresh = achieved.filter { !seen.contains($0.id) }
        guard !fresh.isEmpty else { return }
        achieved.forEach { seen.insert($0.id) }
        seenMilestones = seen.sorted().joined(separator: ",")
        if let newest = fresh.last {
            sheet = .milestone(newest)
        }
    }

    private var momentButton: some View {
        Button { sheet = .moment(prompt: nil) } label: {
            Label("Check in right now", systemImage: "plus")
        }
        .buttonStyle(PrimaryButtonStyle())
        .padding(.horizontal, 16)
    }
}

// MARK: - Morning intention

struct MorningView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var value: String?
    @State private var intention = ""
    @State private var saved = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    SkyView(date: .now, glow: 0.6)
                        .frame(height: 170)
                        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))

                    VStack(alignment: .leading, spacing: 10) {
                        Text("How do you want to show up today?").font(.serif(.title2))
                        Text("Choose one word to carry with you.").foregroundStyle(Theme.mute)
                        FlowLayout(spacing: 8) {
                            ForEach(Library.values, id: \.self) { v in
                                Chip(title: v, selected: value == v) { value = v }
                            }
                        }
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        Text("One small intention").font(.headline)
                        TextField("e.g. Speak up once in the team meeting", text: $intention, axis: .vertical)
                            .lineLimit(2...4)
                            .padding(14)
                            .background(Theme.surface, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Carry this with you").font(.caption.weight(.semibold)).foregroundStyle(Theme.accentInk)
                        Text(Library.affirmationOfTheDay()).font(.serif(.title3, weight: .regular))
                    }
                    .card()

                    Button("Set my intention") { save() }
                        .buttonStyle(PrimaryButtonStyle())
                        .disabled(value == nil)
                }
                .padding(20)
            }
            .background(Theme.canvas)
            .navigationTitle("Morning")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Close") { dismiss() } } }
            .sensoryFeedback(.success, trigger: saved)
        }
    }

    private func save() {
        let c = CheckIn(kind: .morning)
        c.intentionValue = value
        let trimmed = intention.trimmingCharacters(in: .whitespacesAndNewlines)
        c.intention = trimmed.isEmpty ? nil : trimmed
        context.insert(c)
        try? context.save()
        saved = true
        dismiss()
        Encourager.shared.celebrate()
    }
}

