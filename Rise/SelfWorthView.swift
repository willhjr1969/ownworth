import SwiftUI
import SwiftData
import Charts

/// A monthly check using the Rosenberg Self-Esteem Scale (Rosenberg, 1965; public domain).
struct SelfWorthCheckView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \SelfWorthCheck.date) private var history: [SelfWorthCheck]

    @State private var index = -1          // -1 = intro, 0…9 = questions, 10 = result
    @State private var answers: [Int] = []
    @State private var saved: SelfWorthCheck?

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.canvas.ignoresSafeArea()
                Group {
                    if index < 0 { intro }
                    else if index < Library.worthItems.count { question(index) }
                    else { result }
                }
                .id(index)
                .transition(.asymmetric(insertion: .move(edge: .trailing).combined(with: .opacity),
                                        removal: .move(edge: .leading).combined(with: .opacity)))
            }
            .animation(.spring(response: 0.45, dampingFraction: 0.9), value: index)
            .navigationTitle("Self-worth check")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(L(index >= Library.worthItems.count ? "Done" : "Close")) { dismiss() } }
            }
        }
    }

    private var intro: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Image(systemName: "chart.line.uptrend.xyaxis.circle.fill")
                    .font(.system(size: 48)).foregroundStyle(Theme.coral)
                Text("How do you see yourself lately?").font(.serif(.largeTitle))
                Text("Ten short statements, about two minutes. Answer with your first instinct. Repeat it once a month to see how your self-view changes as you practise.")
                if let last = history.last {
                    Label("Last check: \(last.score) of 30 on \(last.date.formatted(date: .abbreviated, time: .omitted))", systemImage: "clock")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Theme.accentInk)
                }
                Text("This uses the Rosenberg Self-Esteem Scale (Rosenberg, 1965), a widely used, public-domain research questionnaire. It's a reflection tool, not a diagnosis or a test you can pass or fail.")
                    .font(.footnote)
                    .foregroundStyle(Theme.mute)
                Button("Begin") { answers = []; index = 0 }
                    .buttonStyle(PrimaryButtonStyle())
            }
            .padding(24)
        }
    }

    private func question(_ i: Int) -> some View {
        VStack(alignment: .leading, spacing: 22) {
            ProgressView(value: Double(i), total: Double(Library.worthItems.count)).tint(Theme.coral)
            Text("\(i + 1) of \(Library.worthItems.count)").font(.caption.weight(.semibold)).foregroundStyle(Theme.mute)
            Text(Library.worthItems[i].text).font(.serif(.title))
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            VStack(spacing: 10) {
                ForEach([3, 2, 1, 0], id: \.self) { value in
                    Button {
                        answers.append(value)
                        if answers.count == Library.worthItems.count { finish() } else { index += 1 }
                    } label: {
                        Text(Library.worthChoices[value])
                            .font(.headline)
                            .frame(maxWidth: .infinity, minHeight: 54)
                            .foregroundStyle(Theme.ink)
                            .background(Theme.surface, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).strokeBorder(Theme.line))
                    }
                    .buttonStyle(.plain)
                }
            }
            if i > 0 {
                Button("Back") { answers.removeLast(); index -= 1 }
                    .font(.subheadline.weight(.semibold))
                    .frame(maxWidth: .infinity)
            }
        }
        .padding(24)
        .sensoryFeedback(.selection, trigger: i)
    }

    private var result: some View {
        let score = saved?.score ?? Library.worthScore(answers)
        let previous = history.dropLast().last
        return ScrollView {
            VStack(spacing: 18) {
                Text("\(score)")
                    .font(.system(size: 84, weight: .semibold, design: .serif))
                    .contentTransition(.numericText())
                Text("out of 30").foregroundStyle(Theme.mute)
                if let previous {
                    let diff = score - previous.score
                    Text(diff > 0 ? L("Up %lld since %@", diff, previous.date.formatted(.dateTime.month(.wide))) :
                         diff < 0 ? L("Down %lld since %@. Hard seasons happen. Be gentle with yourself.", -diff, previous.date.formatted(.dateTime.month(.wide))) :
                         L("The same as last time"))
                        .font(.headline)
                        .foregroundStyle(diff >= 0 ? Theme.accentInk : Theme.mute)
                        .multilineTextAlignment(.center)
                }
                Text("Higher scores reflect a more positive view of yourself. There's no pass mark. What matters is your own direction over time.")
                    .multilineTextAlignment(.center)
                    .font(.serif(.title3, weight: .regular))

                if history.count >= 2 {
                    Chart(history) { c in
                        LineMark(x: .value("Date", c.date), y: .value("Score", c.score))
                            .interpolationMethod(.catmullRom)
                            .foregroundStyle(Theme.coral)
                        PointMark(x: .value("Date", c.date), y: .value("Score", c.score))
                            .foregroundStyle(Theme.coral)
                    }
                    .chartYScale(domain: 0...30)
                    .frame(height: 180)
                    .card()
                }

                if score <= 12 {
                    Text("If you've been feeling this way for a while, talking to a doctor, therapist or someone you trust can really help. You deserve support.")
                        .font(.subheadline)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(Theme.mute)
                }
                Button("Done") { dismiss() }
                    .buttonStyle(PrimaryButtonStyle())
            }
            .padding(24)
        }
    }

    private func finish() {
        let check = SelfWorthCheck(answers: answers)
        context.insert(check)
        try? context.save()
        saved = check
        index = Library.worthItems.count
    }
}

/// Insights card: the trend of monthly checks.
struct SelfWorthCard: View {
    @Query(sort: \SelfWorthCheck.date) private var history: [SelfWorthCheck]
    @State private var taking = false

    private var due: Bool {
        guard let last = history.last else { return true }
        return Date.now.timeIntervalSince(last.date) > 28 * 86_400
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Self-worth over time").font(.serif(.title3))
            if history.isEmpty {
                Text("Take a two-minute check to set your starting point. Repeat monthly to see your growth.")
                    .font(.subheadline).foregroundStyle(Theme.mute)
            } else if history.count == 1, let first = history.first {
                Text("Your starting point: \(first.score) of 30. Check again next month to see your direction.")
                    .font(.subheadline).foregroundStyle(Theme.mute)
            } else {
                Chart(history) { c in
                    AreaMark(x: .value("Date", c.date), yStart: .value("Base", 0), yEnd: .value("Score", c.score))
                        .interpolationMethod(.catmullRom)
                        .foregroundStyle(LinearGradient(colors: [Theme.sage.opacity(0.4), Theme.sage.opacity(0.02)], startPoint: .top, endPoint: .bottom))
                    LineMark(x: .value("Date", c.date), y: .value("Score", c.score))
                        .interpolationMethod(.catmullRom)
                        .foregroundStyle(Theme.pine)
                    PointMark(x: .value("Date", c.date), y: .value("Score", c.score))
                        .foregroundStyle(Theme.pine)
                }
                .chartYScale(domain: 0...30)
                .frame(height: 160)
            }
            if due {
                Button(L(history.isEmpty ? "Take the check" : "Time for this month's check")) { taking = true }
                    .buttonStyle(SecondaryButtonStyle())
            }
        }
        .card()
        .sheet(isPresented: $taking) { SelfWorthCheckView() }
    }
}
