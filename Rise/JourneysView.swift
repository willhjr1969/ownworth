import SwiftUI
import SwiftData

struct JourneysView: View {
    @Environment(Store.self) private var store
    @Query private var steps: [JourneyStep]
    @AppStorage("focus") private var focusRaw = ""
    @State private var path = NavigationPath()
    @State private var showPaywall = false

    private var recommendedID: String {
        let first = focusRaw.split(separator: ",").first.map(String.init)
        return Library.focusAreas.first { $0.id == first }?.journeyID ?? "foundations"
    }

    private func completed(_ j: Journey) -> Int {
        Set(steps.filter { $0.journeyID == j.id }.map(\.day)).count
    }

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text("Short daily lessons with one reflection each. About five minutes a day.")
                        .foregroundStyle(Theme.mute)
                        .padding(.horizontal, 20)

                    if let rec = Library.journey(recommendedID) {
                        featured(rec)
                    }

                    SectionHeader(title: "All journeys")
                        .padding(.horizontal, 20)
                        .padding(.top, 6)

                    VStack(spacing: 12) {
                        ForEach(Library.journeys.filter { $0.id != recommendedID }) { j in
                            row(j)
                        }
                    }
                    .padding(.horizontal, 16)
                }
                .padding(.vertical, 12)
            }
            .background(Theme.canvas)
            .navigationTitle("Journeys")
            .navigationDestination(for: Journey.self) { JourneyDetailView(journey: $0) }
            .sheet(isPresented: $showPaywall) { PaywallView() }
        }
    }

    private func open(_ j: Journey) { path.append(j) }

    private func featured(_ j: Journey) -> some View {
        Button { open(j) } label: {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text(L(completed(j) > 0 ? "In progress" : "Recommended for you"))
                        .font(.caption.weight(.semibold))
                        .padding(.horizontal, 10).padding(.vertical, 5)
                        .background(.white.opacity(0.18), in: Capsule())
                    Spacer()
                    if !j.isFree && !store.hasPlus { PlusBadge() }
                }
                Spacer(minLength: 40)
                Image(systemName: j.symbol).font(.system(size: 34))
                Text(j.title).font(.serif(.title))
                Text(j.subtitle).font(.subheadline).opacity(0.85)
                ProgressView(value: Double(completed(j)), total: Double(j.days.count))
                    .tint(.white)
                    .padding(.top, 4)
                Text("\(completed(j)) of \(j.days.count) days").font(.caption).opacity(0.85)
            }
            .foregroundStyle(.white)
            .padding(22)
            .frame(maxWidth: .infinity, minHeight: 300, alignment: .leading)
            .background(j.gradient, in: RoundedRectangle(cornerRadius: 30, style: .continuous))
            .shadow(color: (j.colors.first ?? .black).opacity(0.35), radius: 24, y: 12)
        }
        .buttonStyle(.plain)
        .padding(.horizontal, 16)
    }

    private func row(_ j: Journey) -> some View {
        Button { open(j) } label: {
            HStack(spacing: 16) {
                Image(systemName: j.symbol)
                    .font(.title2)
                    .foregroundStyle(.white)
                    .frame(width: 60, height: 60)
                    .background(j.gradient, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(j.title).font(.headline).foregroundStyle(Theme.ink)
                        if !j.isFree && !store.hasPlus { PlusBadge() }
                    }
                    Text(j.subtitle).font(.subheadline).foregroundStyle(Theme.mute).lineLimit(2)
                    if !j.isFree && !store.hasPlus && completed(j) == 0 {
                        Text("Day 1 free").font(.caption.weight(.semibold)).foregroundStyle(Theme.accentInk)
                    }
                    if completed(j) > 0 {
                        Text("\(completed(j)) of \(j.days.count) days").font(.caption.weight(.semibold)).foregroundStyle(Theme.accentInk)
                    }
                }
                Spacer(minLength: 0)
            }
            .card(padding: 14)
        }
        .buttonStyle(.plain)
    }
}

struct JourneyDetailView: View {
    let journey: Journey
    @Environment(Store.self) private var store
    @Query private var allSteps: [JourneyStep]
    @State private var showPaywall = false

    private var done: Set<Int> { Set(allSteps.filter { $0.journeyID == journey.id }.map(\.day)) }
    private func isOpen(_ day: JourneyDay) -> Bool { day.number == 1 || done.contains(day.number - 1) }
    /// Day 1 of every journey is free; the rest of a Plus journey needs Plus.
    private func needsPlus(_ day: JourneyDay) -> Bool { !journey.isFree && !store.hasPlus && day.number > 1 }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 10) {
                    Image(systemName: journey.symbol).font(.system(size: 36))
                    Text(journey.title).font(.serif(.largeTitle))
                    Text(journey.subtitle).opacity(0.85)
                    ProgressView(value: Double(done.count), total: Double(journey.days.count)).tint(.white)
                    Text(done.count == journey.days.count ? L("Journey complete. Beautifully done.") : L("%lld of %lld days complete", done.count, journey.days.count))
                        .font(.caption.weight(.semibold))
                }
                .foregroundStyle(.white)
                .padding(24)
                .padding(.top, 40)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(journey.gradient)

                VStack(spacing: 10) {
                    if !journey.isFree && !store.hasPlus {
                        HStack(spacing: 10) {
                            PlusBadge()
                            Text("Day 1 is free. Unlock the full journey with Ownworth Plus.")
                                .font(.subheadline)
                            Spacer(minLength: 0)
                        }
                        .card(padding: 14)
                        .onTapGesture { showPaywall = true }
                    }
                    ForEach(journey.days) { day in
                        let open = isOpen(day)
                        if needsPlus(day) && open {
                            Button { showPaywall = true } label: {
                                HStack(spacing: 14) {
                                    Text("\(day.number)").font(.headline)
                                        .frame(width: 44, height: 44)
                                        .background(Theme.raised, in: Circle())
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text("Day \(day.number)").font(.caption).foregroundStyle(Theme.mute)
                                        Text(day.title).font(.headline).foregroundStyle(Theme.ink)
                                    }
                                    Spacer()
                                    PlusBadge()
                                }
                                .card(padding: 14)
                            }
                            .buttonStyle(.plain)
                        } else {
                        NavigationLink {
                            JourneyDayView(journey: journey, day: day)
                        } label: {
                            HStack(spacing: 14) {
                                ZStack {
                                    Circle().fill(done.contains(day.number) ? AnyShapeStyle(journey.gradient) : AnyShapeStyle(Theme.raised))
                                    if done.contains(day.number) {
                                        Image(systemName: "checkmark").font(.headline).foregroundStyle(.white)
                                    } else {
                                        Text("\(day.number)").font(.headline).foregroundStyle(open ? Theme.ink : Theme.mute)
                                    }
                                }
                                .frame(width: 44, height: 44)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Day \(day.number)").font(.caption).foregroundStyle(Theme.mute)
                                    Text(day.title).font(.headline).foregroundStyle(open ? Theme.ink : Theme.mute)
                                }
                                Spacer()
                                Image(systemName: open ? "chevron.right" : "lock").foregroundStyle(Theme.mute)
                            }
                            .card(padding: 14)
                        }
                        .buttonStyle(.plain)
                        .disabled(!open)
                        }
                    }
                }
                .padding(.horizontal, 16)
            }
            .padding(.bottom, 24)
        }
        .ignoresSafeArea(edges: .top)
        .background(Theme.canvas)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.hidden, for: .navigationBar)
        .sheet(isPresented: $showPaywall) { PaywallView() }
    }
}

struct JourneyDayView: View {
    let journey: Journey
    let day: JourneyDay

    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query private var allSteps: [JourneyStep]
    @State private var response = ""
    @State private var completedTrigger = 0
    @State private var showSupport = false
    private let speaker = Speaker.shared

    private var existing: JourneyStep? {
        allSteps.first { $0.journeyID == journey.id && $0.day == day.number }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                Text("Day \(day.number) · \(journey.title)")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Theme.accentInk)
                Text(day.title).font(.serif(.largeTitle))
                if Speaker.hasNarration(for: Lang.isSpanish ? "\(journey.id)-\(day.number)-es" : "\(journey.id)-\(day.number)") {
                    Label(String(format: L("Narrated by %@"), AppInfo.narrator), systemImage: "waveform")
                        .font(.footnote.italic())
                        .foregroundStyle(Theme.accentInk)
                }
                Text(day.reading)
                    .font(.serif(.body, weight: .regular))
                    .lineSpacing(6)

                VStack(alignment: .leading, spacing: 12) {
                    Label("Reflect", systemImage: "pencil.line")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Theme.accentInk)
                    Text(day.prompt).font(.serif(.title3))
                    if let existing {
                        Text(existing.response.isEmpty ? L("Completed without notes.") : existing.response)
                            .foregroundStyle(Theme.mute)
                        Text("Completed \(existing.date.formatted(date: .abbreviated, time: .omitted))")
                            .font(.caption)
                            .foregroundStyle(Theme.mute)
                    } else {
                        TextField("Write your reflection…", text: $response, axis: .vertical)
                            .lineLimit(5...14)
                            .padding(14)
                            .background(Theme.canvas, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                }
                .card()

                if existing == nil {
                    Button("Complete day \(day.number)") { complete() }
                        .buttonStyle(PrimaryButtonStyle())
                }
            }
            .padding(20)
        }
        .scrollDismissesKeyboard(.interactively)
        .background(Theme.canvas)
        .navigationBarTitleDisplayMode(.inline)
        .sensoryFeedback(.success, trigger: completedTrigger)
        .toolbar {
            Button {
                speaker.play(key: Lang.isSpanish ? "\(journey.id)-\(day.number)-es" : "\(journey.id)-\(day.number)",
                             fallbackText: "\(day.title). \(day.reading) Take a moment to reflect. \(day.prompt)")
            } label: {
                Label(L(speaker.isSpeaking ? "Stop" : (Speaker.hasNarration(for: "\(journey.id)-\(day.number)") ? "Listen (narrated)" : "Listen")),
                      systemImage: speaker.isSpeaking ? "stop.circle.fill" : "speaker.wave.2.fill")
            }
        }
        .onDisappear { speaker.stop() }
        .sheet(isPresented: $showSupport, onDismiss: { dismiss() }) { SupportView() }
    }

    private func complete() {
        let text = response.trimmingCharacters(in: .whitespacesAndNewlines)
        context.insert(JourneyStep(journeyID: journey.id, day: day.number, response: text))
        context.insert(PracticeLog(kind: .journey, minutes: 5))
        try? context.save()
        completedTrigger += 1
        speaker.stop()
        if Safety.needsSupport([text]) {
            showSupport = true
            Encourager.shared.suppress()
        } else {
            dismiss()
            Encourager.shared.celebrate()
        }
    }
}
