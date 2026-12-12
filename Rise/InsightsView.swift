import SwiftUI
import SwiftData
import Charts

struct InsightsView: View {
    @Environment(Store.self) private var store
    @Query(sort: \CheckIn.date) private var checkIns: [CheckIn]
    @Query private var practice: [PracticeLog]
    @Query private var reframes: [Reframe]
    @Query private var vault: [VaultItem]
    @Query private var steps: [JourneyStep]
    @Query(sort: \SelfWorthCheck.date) private var worthChecks: [SelfWorthCheck]

    @State private var range = 7
    @State private var showPaywall = false

    private struct DayPoint: Identifiable {
        let day: Date
        let valence: Double
        var id: Date { day }
    }

    private struct ContextLift: Identifiable {
        let name: String
        let average: Double
        let count: Int
        var id: String { name }
    }

    private var rangeStart: Date {
        Calendar.current.date(byAdding: .day, value: -(range - 1), to: Calendar.current.startOfDay(for: .now)) ?? .now
    }

    private var inRange: [CheckIn] { checkIns.filter { $0.date >= rangeStart && $0.valence != nil } }

    private var points: [DayPoint] {
        let cal = Calendar.current
        let grouped = Dictionary(grouping: inRange) { cal.startOfDay(for: $0.date) }
        return grouped.map { day, entries in
            DayPoint(day: day, valence: entries.compactMap(\.valence).reduce(0, +) / Double(entries.count))
        }
        .sorted { $0.day < $1.day }
    }

    private struct Count: Identifiable {
        let name: String
        let count: Int
        var color: Color = Theme.sage
        var id: String { name }
    }

    private var quadrantCounts: [Count] {
        Quadrant.allCases.map { q in Count(name: q.title, count: inRange.filter { $0.quadrant == q }.count, color: q.color) }
    }

    private var topFeelings: [Count] {
        let counts = Dictionary(grouping: inRange.compactMap(\.feeling)) { $0 }.mapValues(\.count)
        return counts.sorted { $0.value > $1.value }.prefix(5).map { pair in
            Count(name: tr(pair.key), count: pair.value, color: Library.feeling(named: pair.key)?.quadrant.color ?? Theme.sage)
        }
    }

    private var lifts: [ContextLift] {
        var sums: [String: (Double, Int)] = [:]
        for c in checkIns where c.valence != nil {
            for ctx in c.contexts {
                let cur = sums[ctx] ?? (0, 0)
                sums[ctx] = (cur.0 + (c.valence ?? 0), cur.1 + 1)
            }
        }
        return sums.compactMap { key, v in v.1 >= 2 ? ContextLift(name: tr(key), average: v.0 / Double(v.1), count: v.1) : nil }
            .sorted { $0.average > $1.average }
    }

    private var headline: String {
        guard !points.isEmpty else { return L("Your patterns will appear here") }
        let avg = points.map(\.valence).reduce(0, +) / Double(points.count)
        let mood = avg > 0.35 ? "A bright stretch" : avg > 0 ? "A mostly steady stretch" : avg > -0.35 ? "A mixed stretch" : "A hard stretch"
        return L(mood)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    Picker("Range", selection: Binding(
                        get: { range },
                        set: { new in if new == 7 || store.hasPlus { range = new } else { showPaywall = true } })) {
                        Text("7 days").tag(7)
                        Text("30 days").tag(30)
                        Text("90 days").tag(90)
                    }
                    .pickerStyle(.segmented)

                    if let review = weeklyReview { reviewCard(review) }
                    moodCard
                    SelfWorthCard()
                    totalsGrid
                    if !inRange.isEmpty { feelingsCard }
                    liftsCard
                    consistencyCard
                    MilestonesCard(milestones: Milestones.all(checkIns: checkIns, practice: practice, reframes: reframes,
                                                              vault: vault, steps: steps, checks: worthChecks))
                }
                .padding(16)
            }
            .background(Theme.canvas)
            .navigationTitle("Insights")
            .toolbar {
                NavigationLink { HistoryView() } label: { Label("Journal", systemImage: "book.closed") }
            }
            .sheet(isPresented: $showPaywall) { PaywallView() }
        }
    }

    // MARK: Weekly review

    private struct Review {
        let checkIns: Int
        let fullDays: Int
        let wins: Int
        let topFeeling: String?
        let bestContext: String?
        let minutes: Int
    }

    private var weeklyReview: Review? {
        let cal = Calendar.current
        guard let start = cal.date(byAdding: .day, value: -6, to: cal.startOfDay(for: .now)) else { return nil }
        let week = checkIns.filter { $0.date >= start }
        guard week.count >= 2 else { return nil }
        let days = (0..<7).compactMap { cal.date(byAdding: .day, value: -$0, to: .now) }
        let full = days.filter { ProgressMath.status(on: $0, checkIns: checkIns, practice: practice).count == 3 }.count
        let feelings = Dictionary(grouping: week.compactMap(\.feeling)) { $0 }.mapValues(\.count)
        var ctx: [String: (Double, Int)] = [:]
        for c in week { if let v = c.valence { for t in c.contexts { let cur = ctx[t] ?? (0, 0); ctx[t] = (cur.0 + v, cur.1 + 1) } } }
        let best = ctx.filter { $0.value.1 >= 2 && $0.value.0 / Double($0.value.1) > 0.2 }
            .max { $0.value.0 / Double($0.value.1) < $1.value.0 / Double($1.value.1) }?.key
        let mins = Int(practice.filter { $0.date >= start }.reduce(0) { $0 + $1.minutes })
        return Review(checkIns: week.count, fullDays: full, wins: week.reduce(0) { $0 + $1.wins.count },
                      topFeeling: feelings.max { $0.value < $1.value }?.key, bestContext: best, minutes: mins)
    }

    private func reviewCard(_ r: Review) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Your week in review", systemImage: "calendar")
                .font(.caption.weight(.semibold))
                .foregroundStyle(Color(hex: 0xE8D3A2))
            Text(reviewSentence(r))
                .font(.serif(.title3, weight: .regular))
                .foregroundStyle(.white)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(22)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(LinearGradient(colors: [Color(hex: 0x2C3632), Color(hex: 0x121A17)], startPoint: .topLeading, endPoint: .bottomTrailing),
                    in: RoundedRectangle(cornerRadius: 26, style: .continuous))
    }

    private func reviewSentence(_ r: Review) -> String {
        var parts = [L("You checked in %lld times this week", r.checkIns)]
        if r.fullDays > 0 { parts.append(r.fullDays == 1 ? L("closed all three rings on 1 day") : L("closed all three rings on %lld days", r.fullDays)) }
        if r.wins > 0 { parts.append(r.wins == 1 ? L("wrote down 1 win") : L("wrote down %lld wins", r.wins)) }
        var text = parts.joined(separator: ", ") + "."
        if let f = r.topFeeling { text += L(" The word you used most was “%@”.", tr(f).lowercased()) }
        if let b = r.bestContext { text += L(" Your brighter moments often involved %@.", tr(b).lowercased()) }
        if r.minutes > 0 { text += L(" You gave yourself %lld minutes of practice.", r.minutes) }
        return text
    }

    // MARK: Cards

    private var moodCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(headline).font(.serif(.title2))
            if points.count < 2 {
                ContentUnavailableView("Check in a few times",
                                       systemImage: "chart.line.uptrend.xyaxis",
                                       description: Text("After two or more days of check-ins, your mood line appears here."))
                    .frame(minHeight: 200)
            } else {
                Chart {
                    ForEach(points) { p in
                        AreaMark(x: .value("Day", p.day, unit: .day),
                                 yStart: .value("Base", -1),
                                 yEnd: .value("Mood", p.valence))
                            .interpolationMethod(.catmullRom)
                            .foregroundStyle(LinearGradient(colors: [Theme.coral.opacity(0.35), Theme.coral.opacity(0.02)],
                                                            startPoint: .top, endPoint: .bottom))
                        LineMark(x: .value("Day", p.day, unit: .day), y: .value("Mood", p.valence))
                            .interpolationMethod(.catmullRom)
                            .foregroundStyle(Theme.coral)
                            .lineStyle(StrokeStyle(lineWidth: 3, lineCap: .round))
                        PointMark(x: .value("Day", p.day, unit: .day), y: .value("Mood", p.valence))
                            .foregroundStyle(Theme.coral)
                            .symbolSize(30)
                    }
                    RuleMark(y: .value("Neutral", 0))
                        .foregroundStyle(Theme.line)
                        .lineStyle(StrokeStyle(lineWidth: 1, dash: [4, 4]))
                }
                .chartYScale(domain: -1...1)
                .chartYAxis {
                    AxisMarks(position: .leading, values: [-1.0, 0.0, 1.0]) { value in
                        AxisGridLine()
                        AxisValueLabel {
                            if let v = value.as(Double.self) {
                                Text(L(v > 0.5 ? "Pleasant" : v < -0.5 ? "Unpleasant" : "Neutral"))
                            }
                        }
                    }
                }
                .frame(height: 220)
                .accessibilityLabel("Mood over the last \(range) days")
            }
        }
        .card()
    }

    private var totalsGrid: some View {
        let wins = checkIns.reduce(0) { $0 + $1.wins.count }
        let minutes = Int(practice.reduce(0) { $0 + $1.minutes })
        return LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
            stat("\(ProgressMath.streak(checkIns: checkIns, practice: practice))", "Day streak", "flame")
            stat("\(wins)", "Wins written", "checkmark.seal")
            stat("\(reframes.count)", "Thoughts reframed", "arrow.triangle.2.circlepath")
            stat("\(minutes)", "Minutes of practice", "timer")
            stat("\(vault.count)", "In your vault", "lock.shield")
            stat("\(steps.count)", "Journey days", "map")
        }
    }

    private func stat(_ value: String, _ label: String, _ symbol: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Image(systemName: symbol).foregroundStyle(Theme.accentInk)
            Text(value).font(.system(.largeTitle, design: .serif, weight: .semibold)).contentTransition(.numericText())
            Text(L(label)).font(.subheadline).foregroundStyle(Theme.mute)
        }
        .card(padding: 16)
    }

    private var feelingsCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("How you've felt").font(.serif(.title3))
            Chart(quadrantCounts) { item in
                BarMark(x: .value("Check-ins", item.count), y: .value("Area", item.name))
                    .foregroundStyle(item.color)
                    .cornerRadius(6)
                    .annotation(position: .trailing) {
                        Text("\(item.count)").font(.caption).foregroundStyle(Theme.mute)
                    }
            }
            .chartXAxis(.hidden)
            .frame(height: 170)

            if !topFeelings.isEmpty {
                Text("Words you used most").font(.subheadline.weight(.semibold)).padding(.top, 4)
                FlowLayout(spacing: 8) {
                    ForEach(topFeelings) { f in
                        Text("\(f.name) · \(f.count)")
                            .font(.subheadline)
                            .padding(.horizontal, 12).padding(.vertical, 7)
                            .background(f.color.opacity(0.2), in: Capsule())
                    }
                }
            }
        }
        .card()
    }

    private var liftsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("What lifts you").font(.serif(.title3))
                Spacer()
                if !store.hasPlus { PlusBadge() }
            }
            Text("The parts of life that go with your best and hardest moments, based on what you tag in check-ins.")
                .font(.subheadline)
                .foregroundStyle(Theme.mute)

            if !store.hasPlus {
                Button("Unlock with Ownworth Plus") { showPaywall = true }
                    .buttonStyle(SecondaryButtonStyle())
            } else if lifts.isEmpty {
                Text("Tag what's shaping your mood in a few more check-ins to see this.")
                    .font(.subheadline)
                    .foregroundStyle(Theme.mute)
            } else {
                Chart(lifts) { l in
                    BarMark(x: .value("Average mood", l.average), y: .value("Context", l.name))
                        .foregroundStyle(l.average >= 0 ? Theme.sage : Theme.coral)
                        .cornerRadius(6)
                }
                .chartXScale(domain: -1...1)
                .chartXAxis {
                    AxisMarks(values: [-1.0, 0.0, 1.0]) { value in
                        AxisGridLine()
                        AxisValueLabel {
                            if let v = value.as(Double.self) {
                                Text(L(v > 0.5 ? "Lifts" : v < -0.5 ? "Weighs" : ""))
                            }
                        }
                    }
                }
                .frame(height: CGFloat(max(lifts.count, 2)) * 36)
            }
        }
        .card()
    }

    private var consistencyCard: some View {
        let cal = Calendar.current
        let active = ProgressMath.activeDays(checkIns: checkIns, practice: practice)
        let today = cal.startOfDay(for: .now)
        let days: [Date] = (0..<35).reversed().compactMap { cal.date(byAdding: .day, value: -$0, to: today) }
        return VStack(alignment: .leading, spacing: 12) {
            Text("Last five weeks").font(.serif(.title3))
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 7), spacing: 8) {
                ForEach(days, id: \.self) { d in
                    RoundedRectangle(cornerRadius: 7, style: .continuous)
                        .fill(active.contains(d) ? AnyShapeStyle(LinearGradient(colors: [Theme.coral, Theme.gold], startPoint: .bottomLeading, endPoint: .topTrailing)) : AnyShapeStyle(Theme.raised))
                        .aspectRatio(1, contentMode: .fit)
                        .overlay {
                            if cal.isDateInToday(d) {
                                RoundedRectangle(cornerRadius: 7, style: .continuous).strokeBorder(Theme.ink, lineWidth: 1.5)
                            }
                        }
                        .accessibilityLabel("\(d.formatted(date: .abbreviated, time: .omitted)): \(active.contains(d) ? "active" : "no activity")")
                }
            }
            Text("\(days.filter { active.contains($0) }.count) of 35 days with a check-in or practice")
                .font(.footnote)
                .foregroundStyle(Theme.mute)
        }
        .card()
    }
}
