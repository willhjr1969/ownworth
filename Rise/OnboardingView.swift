import SwiftUI

struct OnboardingView: View {
    var onFinish: () -> Void

    private enum Step: Int, CaseIterable { case welcome, name, focus, rhythm, plan }

    @State private var step: Step = .welcome
    @AppStorage("name") private var name = ""
    @AppStorage("focus") private var focusRaw = ""
    @AppStorage(Reminders.morningKey) private var remindMorning = true
    @AppStorage(Reminders.eveningKey) private var remindEvening = true
    @AppStorage(Reminders.morningTimeKey) private var morningMinutes = 8 * 60
    @AppStorage(Reminders.eveningTimeKey) private var eveningMinutes = 20 * 60 + 30
    @State private var focus: Set<String> = []
    @FocusState private var nameFocused: Bool

    private var recommended: Journey {
        let first = Library.focusAreas.first { focus.contains($0.id) }
        return Library.journey(first?.journeyID ?? "foundations") ?? Library.journeys[0]
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            SkyView(date: .now, glow: Double(step.rawValue) / 4)
                .ignoresSafeArea()

            VStack(spacing: 0) {
                progressDots
                    .padding(.top, 8)
                Spacer()
                panel
                    .padding(.horizontal, 16)
                    .padding(.bottom, 12)
            }
        }
        .animation(.spring(response: 0.55, dampingFraction: 0.85), value: step)
    }

    private var progressDots: some View {
        HStack(spacing: 6) {
            ForEach(Step.allCases, id: \.self) { s in
                Capsule()
                    .fill(.white.opacity(s.rawValue <= step.rawValue ? 0.95 : 0.35))
                    .frame(width: s == step ? 22 : 7, height: 7)
            }
        }
        .opacity(step == .welcome ? 0 : 1)
        .accessibilityHidden(true)
    }

    @ViewBuilder
    private var panel: some View {
        VStack(alignment: .leading, spacing: 20) {
            switch step {
            case .welcome: welcome
            case .name: namePage
            case .focus: focusPage
            case .rhythm: rhythmPage
            case .plan: planPage
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 32, style: .continuous))
        .id(step)
        .transition(.asymmetric(insertion: .move(edge: .trailing).combined(with: .opacity),
                                removal: .move(edge: .leading).combined(with: .opacity)))
    }

    // MARK: Pages

    private var welcome: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Ownworth")
                .font(.system(size: 56, weight: .semibold, design: .serif))
            Text("Build a kinder, steadier relationship with yourself, a few minutes a day.")
                .font(.serif(.title3, weight: .regular))
                .foregroundStyle(.secondary)
            VStack(alignment: .leading, spacing: 10) {
                feature("sun.horizon", "Bookend your days with an intention and a reflection")
                feature("map", "Guided journeys built on CBT and self-compassion")
                feature("lock.shield", "Private by design. Your journal stays on your iPhone")
            }
            .padding(.vertical, 6)
            next("Begin")
        }
    }

    private var namePage: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("What should we call you?").font(.serif(.title))
            TextField("Your first name", text: $name)
                .textContentType(.givenName)
                .submitLabel(.continue)
                .focused($nameFocused)
                .font(.title3)
                .padding(16)
                .background(Theme.surface, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                .onSubmit { advance() }
                .onAppear { nameFocused = true }
            next(L(name.trimmingCharacters(in: .whitespaces).isEmpty ? "Skip" : "Continue"))
        }
    }

    private var focusPage: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(name.isEmpty ? L("What would you like to work on?") : L("What would you like to work on, %@?", name))
                .font(.serif(.title))
            Text("Choose any that fit. We'll shape your plan around them.")
                .foregroundStyle(.secondary)
            FlowLayout(spacing: 8) {
                ForEach(Library.focusAreas) { area in
                    Chip(title: area.title, symbol: area.symbol, selected: focus.contains(area.id)) {
                        if focus.contains(area.id) { focus.remove(area.id) } else { focus.insert(area.id) }
                    }
                }
            }
            next("Continue").disabled(focus.isEmpty)
        }
    }

    private var rhythmPage: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Find your rhythm").font(.serif(.title))
            Text("Two gentle check-ins a day are where the change happens. We'll remind you, never nag.")
                .foregroundStyle(.secondary)
            VStack(spacing: 0) {
                reminderRow("Morning intention", symbol: "sunrise", on: $remindMorning, minutes: $morningMinutes)
                Divider().padding(.leading, 44)
                reminderRow("Evening reflection", symbol: "moon.stars", on: $remindEvening, minutes: $eveningMinutes)
            }
            .padding(.vertical, 4)
            .background(Theme.surface, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            Button("Continue") {
                Task {
                    if remindMorning || remindEvening {
                        let granted = await Reminders.requestPermission()
                        if !granted { remindMorning = false; remindEvening = false }
                    }
                    Reminders.reschedule()
                    advance()
                }
            }
            .buttonStyle(PrimaryButtonStyle())
        }
    }

    private var planPage: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(name.isEmpty ? L("Your plan is ready") : L("%@, your plan is ready", name))
                .font(.serif(.title))
            HStack(spacing: 14) {
                Image(systemName: recommended.symbol)
                    .font(.title2)
                    .foregroundStyle(.white)
                    .frame(width: 54, height: 54)
                    .background(recommended.gradient, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                VStack(alignment: .leading, spacing: 2) {
                    Text("Start with").font(.caption).foregroundStyle(.secondary)
                    Text(recommended.title).font(.headline)
                    Text("\(recommended.days.count) days · about 5 minutes each").font(.footnote).foregroundStyle(.secondary)
                }
            }
            HStack(spacing: 16) {
                DayRings(morning: true, practice: true, evening: true, size: 64, lineWidth: 7)
                Text("Each day, close three rings: a morning intention, one practice, and an evening reflection.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Text(consent)
                .font(.footnote)
                .foregroundStyle(.secondary)
                .tint(Theme.accentInk)
            Button("Start rising") {
                focusRaw = Library.focusAreas.map(\.id).filter { focus.contains($0) }.joined(separator: ",")
                onFinish()
            }
            .buttonStyle(PrimaryButtonStyle(color: Theme.coral, textColor: Color(hex: 0x1A0F0B)))
        }
    }

    // MARK: Pieces

    private var consent: AttributedString {
        let md = L("Ownworth is for self-reflection and wellbeing, not medical care. By continuing you agree to the [Terms of Use](%@) and [Privacy Policy](%@). You must be 13 or older.", Links.terms.absoluteString, Links.privacy.absoluteString)
        return (try? AttributedString(markdown: md)) ?? AttributedString("By continuing you agree to the Terms of Use and Privacy Policy. You must be 13 or older.")
    }

    private func feature(_ symbol: String, _ text: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: symbol).foregroundStyle(Theme.coral).frame(width: 24)
            Text(L(text)).font(.subheadline)
        }
    }

    private func next(_ title: String) -> some View {
        Button(L(title)) { advance() }
            .buttonStyle(PrimaryButtonStyle())
    }

    private func advance() {
        nameFocused = false
        name = name.trimmingCharacters(in: .whitespaces)
        if let n = Step(rawValue: step.rawValue + 1) { step = n }
    }

    private func reminderRow(_ title: String, symbol: String, on: Binding<Bool>, minutes: Binding<Int>) -> some View {
        HStack(spacing: 12) {
            Image(systemName: symbol).foregroundStyle(Theme.coral).frame(width: 24)
            Toggle(L(title), isOn: on)
            if on.wrappedValue {
                DatePicker("", selection: minutes.asTime, displayedComponents: .hourAndMinute)
                    .labelsHidden()
            }
        }
        .padding(.horizontal, 14)
        .frame(minHeight: 56)
    }
}

extension Binding where Value == Int {
    /// Minutes after midnight presented as a Date for DatePicker.
    var asTime: Binding<Date> {
        Binding<Date>(
            get: {
                Calendar.current.date(bySettingHour: wrappedValue / 60, minute: wrappedValue % 60, second: 0, of: .now) ?? .now
            },
            set: { date in
                let c = Calendar.current.dateComponents([.hour, .minute], from: date)
                wrappedValue = (c.hour ?? 0) * 60 + (c.minute ?? 0)
            })
    }
}
