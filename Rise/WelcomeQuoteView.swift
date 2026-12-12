import SwiftUI

/// The first thing people see each time they open Ownworth: a quote, a thank-you,
/// and the founder's signature. It also appears once right after someone subscribes.
struct WelcomeQuoteView: View {
    enum Mode { case welcome, member, purchased }

    let mode: Mode
    let onFinish: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOver
    @State private var shown = false
    @State private var finished = false
    /// Chosen once, so the line can't change while the screen fades away.
    @State private var quote: String

    init(mode: Mode, onFinish: @escaping () -> Void) {
        self.mode = mode
        self.onFinish = onFinish
        _quote = State(initialValue: Self.pickQuote(for: mode))
    }

    /// Original lines from the app's own affirmation collections.
    static let quotes = [
        "I don't have to be fearless to be brave.",
        "I can be a work in progress and still be worthy of respect.",
        "My worth is not up for negotiation.",
        "I am becoming someone I'm proud of.",
        "I have done hard things before. I can do this one too.",
        "I am allowed to take up space.",
        "Progress, not perfection, is the goal.",
        "This feeling is temporary. My worth is not.",
        "I am enough, exactly as I am right now.",
        "I can start again as many times as I need to.",
        "I am lovable exactly as I am.",
        "I am more than my productivity."
    ]

    /// The founder's favourite line opens the very first launch and every thank-you;
    /// after that the quote changes each day.
    private static func pickQuote(for mode: Mode) -> String {
        if mode == .purchased || !UserDefaults.standard.bool(forKey: "welcomeShownBefore") { return quotes[0] }
        let day = Calendar.current.ordinality(of: .day, in: .era, for: .now) ?? 0
        return quotes[day % quotes.count]
    }

    private var eyebrow: String {
        switch mode {
        case .welcome: "Welcome"
        case .member, .purchased: "Thank you"
        }
    }

    private var thanks: String {
        switch mode {
        case .welcome: "Thank you for choosing Ownworth."
        case .member: "Thank you for being an Ownworth Plus member. Your support keeps this app independent."
        case .purchased: "Thank you for your purchase. Welcome to Ownworth Plus."
        }
    }

    var body: some View {
        ZStack {
            Color(hex: 0x0A0D0C).ignoresSafeArea()
            RadialGradient(colors: [Color(hex: 0xC9A46A, opacity: 0.16), .clear],
                           center: .init(x: 0.5, y: 0.38), startRadius: 0, endRadius: 420)
                .ignoresSafeArea()

            VStack(spacing: 28) {
                Spacer()
                Eyebrow(text: eyebrow)

                Text("“" + tr(quote).replacingOccurrences(of: "'", with: "’") + "”")
                    .font(.system(.title, design: .serif).italic())
                    .foregroundStyle(Theme.ivory)
                    .multilineTextAlignment(.center)
                    .lineSpacing(6)
                    .padding(.horizontal, 34)
                    .minimumScaleFactor(0.7)

                OrnamentRule().frame(width: 140)

                Text(L(thanks))
                    .font(.callout)
                    .foregroundStyle(Theme.ivory.opacity(0.72))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 44)

                Image("FounderSignature")
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: 250)
                    .accessibilityLabel(String(format: L("Signed, %@, founder"), AppInfo.founder))

                Spacer()
                Text(L("Tap to begin"))
                    .font(.caption.weight(.semibold))
                    .tracking(1.4)
                    .textCase(.uppercase)
                    .foregroundStyle(Theme.ivory.opacity(0.4))
                    .padding(.bottom, 24)
            }
            .opacity(shown ? 1 : 0)
            .offset(y: shown || reduceMotion ? 0 : 12)
        }
        .contentShape(Rectangle())
        .onTapGesture(perform: finish)
        .accessibilityElement(children: .contain)
        .accessibilityAction(named: L("Begin"), finish)
        .accessibilityAddTraits(.isButton)
        .task {
            withAnimation(.easeOut(duration: reduceMotion ? 0.2 : 1.1).delay(0.15)) { shown = true }
            // Give people time to read; with VoiceOver on, wait for a tap instead.
            guard !voiceOver else { return }
            try? await Task.sleep(for: .seconds(mode == .purchased ? 6 : 5))
            finish()
        }
    }

    private func finish() {
        guard !finished else { return }
        finished = true
        UserDefaults.standard.set(true, forKey: "welcomeShownBefore")
        onFinish()
    }
}
