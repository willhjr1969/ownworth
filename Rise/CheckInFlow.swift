import SwiftUI
import SwiftData
import StoreKit

/// Feelings map → word → what's shaping it → reflection → done.
struct CheckInFlow: View {
    let kind: CheckInKind
    let prompt: String?

    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.requestReview) private var requestReview
    @Query private var allCheckIns: [CheckIn]

    private enum Step: Int { case map, word, context, reflect, done }

    @State private var step: Step = .map
    @State private var quadrant: Quadrant?
    @State private var feeling: Feeling?
    @State private var contexts: Set<String> = []
    @State private var wins = ["", "", ""]
    @State private var note = ""
    @State private var saveWinsToVault = true
    @State private var savedCount = 0
    @State private var showSupport = false

    private var title: String {
        switch kind {
        case .evening: L("Evening reflection")
        case .moment: L("Check in")
        case .morning: L("Morning")
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.canvas.ignoresSafeArea()
                Group {
                    switch step {
                    case .map: mapStep
                    case .word: wordStep
                    case .context: contextStep
                    case .reflect: reflectStep
                    case .done: doneStep
                    }
                }
                .transition(.asymmetric(insertion: .move(edge: .trailing).combined(with: .opacity),
                                        removal: .move(edge: .leading).combined(with: .opacity)))
            }
            .animation(.spring(response: 0.5, dampingFraction: 0.88), value: step)
            .navigationTitle(step == .done ? "" : title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    if step != .done {
                        Button("Close") { dismiss() }
                    }
                }
                ToolbarItem(placement: .topBarLeading) {
                    if step == .word || step == .context || step == .reflect {
                        Button {
                            if let prev = Step(rawValue: step.rawValue - 1) { step = prev }
                        } label: { Image(systemName: "chevron.left") }
                        .accessibilityLabel("Back")
                    }
                }
            }
            .sensoryFeedback(.success, trigger: savedCount)
            .sheet(isPresented: $showSupport) { SupportView() }
        }
        .interactiveDismissDisabled(step == .reflect)
    }

    // MARK: Step 1 — the feelings map

    private var mapStep: some View {
        VStack(alignment: .leading, spacing: 18) {
            if let prompt {
                Text(prompt)
                    .font(.serif(.title3, weight: .regular))
                    .foregroundStyle(Theme.mute)
            }
            Text("How are you feeling, really?").font(.serif(.title))
            Text("Tap the area that fits best. There are no wrong answers.")
                .foregroundStyle(Theme.mute)

            VStack(spacing: 10) {
                HStack {
                    Text("Unpleasant").font(.caption).foregroundStyle(Theme.mute)
                    Spacer()
                    Text("Pleasant").font(.caption).foregroundStyle(Theme.mute)
                }
                Grid(horizontalSpacing: 10, verticalSpacing: 10) {
                    GridRow {
                        quadrantTile(.tense)
                        quadrantTile(.bright)
                    }
                    GridRow {
                        quadrantTile(.low)
                        quadrantTile(.settled)
                    }
                }
                HStack {
                    Image(systemName: "arrow.up").font(.caption2)
                    Text("Higher energy at the top, lower at the bottom").font(.caption)
                }
                .foregroundStyle(Theme.mute)
            }
            Spacer(minLength: 0)
        }
        .padding(20)
    }

    private func quadrantTile(_ q: Quadrant) -> some View {
        Button {
            quadrant = q
            step = .word
        } label: {
            VStack(alignment: .leading, spacing: 4) {
                Spacer()
                Text(q.title).font(.serif(.title2)).foregroundStyle(.white)
                Text(Library.feelings(in: q).prefix(3).map(\.display).joined(separator: ", "))
                    .font(.footnote)
                    .foregroundStyle(.white.opacity(0.85))
            }
            .padding(16)
            .frame(maxWidth: .infinity, minHeight: 150, alignment: .leading)
            .background(q.gradient, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
            .overlay(alignment: .topTrailing) {
                Circle().fill(.white.opacity(0.25)).frame(width: 34, height: 34).padding(14)
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(q.title): \(q.subtitle)")
    }

    // MARK: Step 2 — the word

    private var wordStep: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                if let quadrant {
                    Text("Which word fits?").font(.serif(.title))
                    Text(quadrant.subtitle).foregroundStyle(Theme.mute)
                    ForEach(Library.feelings(in: quadrant)) { f in
                        Button {
                            feeling = f
                            step = .context
                        } label: {
                            HStack(spacing: 14) {
                                Circle().fill(quadrant.gradient).frame(width: 14, height: 14)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(f.display).font(.headline).foregroundStyle(Theme.ink)
                                    Text(f.meaningText).font(.subheadline).foregroundStyle(Theme.mute)
                                }
                                Spacer()
                                Image(systemName: "chevron.right").foregroundStyle(Theme.mute)
                            }
                            .card(padding: 16)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(20)
        }
    }

    // MARK: Step 3 — context

    private var contextStep: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("What's shaping this?").font(.serif(.title))
            Text("Choose any that play a part.").foregroundStyle(Theme.mute)
            FlowLayout(spacing: 8) {
                ForEach(Library.contexts, id: \.self) { c in
                    Chip(title: c, selected: contexts.contains(c)) {
                        if contexts.contains(c) { contexts.remove(c) } else { contexts.insert(c) }
                    }
                }
            }
            Spacer()
            Button("Continue") { step = .reflect }
                .buttonStyle(PrimaryButtonStyle())
        }
        .padding(20)
    }

    // MARK: Step 4 — reflect

    private var reflectStep: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                if kind == .evening {
                    Text("Three things you did well today").font(.serif(.title2))
                    Text("Small counts. Getting out of bed on a hard day counts.")
                        .foregroundStyle(Theme.mute)
                    ForEach(0..<3, id: \.self) { i in
                        TextField(L(["Something you handled or finished", "A moment you were kind, to anyone", "A small win"][i]), text: $wins[i])
                            .padding(14)
                            .background(Theme.surface, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                    Toggle("Save my wins to the Worth Vault", isOn: $saveWinsToVault)
                        .font(.subheadline)
                        .tint(Theme.coral)
                }

                Text(prompt ?? L(kind == .evening ? "What would you say to a friend who had your day?" : "Anything you want to get off your chest?"))
                    .font(.serif(.title3))
                TextField("Write freely. This stays on your iPhone.", text: $note, axis: .vertical)
                    .lineLimit(4...12)
                    .padding(14)
                    .background(Theme.surface, in: RoundedRectangle(cornerRadius: 14, style: .continuous))

                Button("Save") { save() }
                    .buttonStyle(PrimaryButtonStyle())
                    .padding(.top, 6)
            }
            .padding(20)
        }
        .scrollDismissesKeyboard(.interactively)
    }

    // MARK: Step 5 — done

    private var doneStep: some View {
        VStack(spacing: 20) {
            Spacer()
            ZStack {
                Circle().fill((quadrant ?? .settled).gradient).frame(width: 120, height: 120)
                Image(systemName: "checkmark").font(.system(size: 44, weight: .bold)).foregroundStyle(.white)
            }
            .phaseAnimator([0.9, 1.0]) { v, s in v.scaleEffect(s) } animation: { _ in .spring(response: 0.5, dampingFraction: 0.5) }
            Text(L(kind == .evening ? "Day reflected." : "Checked in."))
                .font(.serif(.largeTitle))
            if let feeling {
                Text("You named it: \(feeling.display.lowercased()).")
                    .font(.headline)
                    .foregroundStyle(Theme.mute)
            }
            Text((quadrant ?? .settled).response)
                .multilineTextAlignment(.center)
                .font(.serif(.title3, weight: .regular))
                .padding(.horizontal, 28)
            if let quadrant, !quadrant.isPleasant {
                Label("Try a self-compassion break in Tools", systemImage: "heart")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Theme.accentInk)
            }
            Spacer()
            Button("Done") { finishAndMaybeAskForRating() }
                .buttonStyle(PrimaryButtonStyle())
                .padding(.horizontal, 20)
                .padding(.bottom, 12)
        }
    }

    /// Only after a pleasant evening, never after a hard moment.
    private func finishAndMaybeAskForRating() {
        let pleasant = quadrant?.isPleasant ?? false
        let days = Set(allCheckIns.map { Calendar.current.startOfDay(for: $0.date) }).count
        let ask = kind == .evening && pleasant && !showSupport && ReviewPolicy.shouldAsk(activeDays: days)
        dismiss()
        if ask {
            Task {
                try? await Task.sleep(for: .seconds(1.2))
                requestReview()
            }
        }
    }

    private func save() {
        let entry = CheckIn(kind: kind)
        entry.feeling = feeling?.word
        entry.quadrantRaw = quadrant?.rawValue
        entry.valence = feeling?.valence
        entry.contexts = Library.contexts.filter { contexts.contains($0) }
        let cleanWins = wins.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
        entry.wins = cleanWins
        let trimmedNote = note.trimmingCharacters(in: .whitespacesAndNewlines)
        entry.note = trimmedNote.isEmpty ? nil : trimmedNote
        entry.prompt = prompt
        context.insert(entry)

        if kind == .evening && saveWinsToVault {
            for w in cleanWins { context.insert(VaultItem(kind: .win, text: w)) }
        }
        try? context.save()

        if let v = feeling?.valence {
            let daily = kind == .evening
            Task { await HealthSync.logMood(valence: v, date: .now, daily: daily) }
        }
        savedCount += 1
        step = .done
        if Safety.needsSupport([note] + cleanWins) {
            showSupport = true
            Encourager.shared.suppress()
        }
    }
}
