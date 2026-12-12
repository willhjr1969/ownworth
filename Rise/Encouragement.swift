import SwiftUI

/// Short, warm lines that pop up now and then to encourage people to be their best.
enum Encouragement {
    static let enabledKey = "encouragementOn"
    static let middayKey = "middayBoost"

    static let lines = [
        "You showed up today. That already counts.",
        "Small steps still move you forward.",
        "Be proud of how far you've come.",
        "You are allowed to be both a masterpiece and a work in progress.",
        "Your effort matters, even when no one sees it.",
        "Progress over perfection. Always.",
        "You've handled hard things before. You can handle today.",
        "Speak to yourself like someone you love.",
        "One brave choice can change your whole day.",
        "You're doing better than you think.",
        "Rest if you need to. Then keep going.",
        "Your best looks different every day, and that's okay.",
        "Believe in the person you're becoming.",
        "Every day you practise, you get a little stronger.",
        "Kindness to yourself is a strength, not a weakness.",
        "You don't need permission to grow.",
        "The fact that you're trying says a lot about you.",
        "Today is a good day to be gentle with yourself.",
        "Your voice and your ideas deserve space.",
        "Keep the promise you made to yourself today.",
        "Courage isn't loud. Sometimes it's just trying again.",
        "You are worth the time you're giving yourself.",
        "Look for one thing you did well today.",
        "Growth is quiet. Trust the process.",
        "You bring something to this world no one else can.",
        "Mistakes mean you're learning. Keep learning.",
        "Stand a little taller. You've earned it.",
        "Your future self will thank you for today.",
        "Be your own biggest supporter today.",
        "Go be the best version of you. You've got this."
    ]

    static func random() -> String { tr(lines.randomElement() ?? lines[0]) }
}

@MainActor
@Observable
final class Encourager {
    static let shared = Encourager()

    var message: String?
    private var lastShown: Date? = {
        let t = UserDefaults.standard.double(forKey: "encourageLast")
        return t > 0 ? Date(timeIntervalSince1970: t) : nil
    }()
    private var suppressedUntil: Date = .distantPast
    private var hideTask: Task<Void, Never>?

    private var enabled: Bool {
        UserDefaults.standard.object(forKey: Encouragement.enabledKey) as? Bool ?? true
    }

    /// Call after an entry that suggested distress: no cheerful pop-ups for a while.
    func suppress(hours: Double = 6) {
        suppressedUntil = Date.now.addingTimeInterval(hours * 3600)
        hide()
    }

    /// When the app opens: at most once every 4 hours.
    func appOpened() {
        if let last = lastShown, Date.now.timeIntervalSince(last) < 4 * 3600 { return }
        show(Encouragement.random(), delay: 1.5)
    }

    /// After finishing a practice (journey day, reframe, break, vault entry).
    func celebrate(_ text: String? = nil) {
        show(text ?? Encouragement.random(), delay: 0.6)
    }

    func hide() {
        hideTask?.cancel()
        withAnimation(.spring(response: 0.45, dampingFraction: 0.85)) { message = nil }
    }

    private func show(_ text: String, delay: Double) {
        guard enabled, Date.now >= suppressedUntil else { return }
        hideTask?.cancel()
        hideTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(delay))
            guard !Task.isCancelled, let self else { return }
            withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) { self.message = text }
            self.lastShown = .now
            UserDefaults.standard.set(Date.now.timeIntervalSince1970, forKey: "encourageLast")
            try? await Task.sleep(for: .seconds(6))
            guard !Task.isCancelled else { return }
            withAnimation(.easeOut(duration: 0.4)) { self.message = nil }
        }
    }
}

/// The pop-up itself: a soft glass card that slides down from the top.
struct EncouragementBanner: View {
    @State private var encourager = Encourager.shared

    var body: some View {
        if let text = encourager.message {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(LinearGradient(colors: [Color(hex: 0xFFC2A1), Theme.coral], startPoint: .top, endPoint: .bottom))
                        .frame(width: 38, height: 38)
                    Image(systemName: "sun.max.fill")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(.white)
                }
                Text(text)
                    .font(.serif(.headline, weight: .regular))
                    .foregroundStyle(Theme.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).strokeBorder(Theme.line.opacity(0.6)))
            .shadow(color: .black.opacity(0.15), radius: 20, y: 8)
            .padding(.horizontal, 14)
            .padding(.top, 6)
            .transition(.move(edge: .top).combined(with: .opacity))
            .onTapGesture { encourager.hide() }
            .gesture(DragGesture(minimumDistance: 10).onEnded { v in if v.translation.height < 0 { encourager.hide() } })
            .sensoryFeedback(.impact(weight: .light), trigger: text)
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isButton)
            .accessibilityHint(L("Tap to dismiss"))
        }
    }
}
