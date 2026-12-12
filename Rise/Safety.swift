import SwiftUI

/// A gentle safety net. Everything runs on the device; nothing is sent anywhere.
enum Safety {
    private static let phrases = [
        "suicide", "suicidal", "kill myself", "killing myself", "end my life", "ending my life",
        "want to die", "wanna die", "don't want to live", "dont want to live", "do not want to live",
        "no reason to live", "better off dead", "better off without me", "end it all",
        "self harm", "self-harm", "selfharm", "hurt myself", "hurting myself", "cut myself", "cutting myself",
        "overdose", "take my own life"
    ]

    /// True when the text suggests the person may be in crisis.
    static func needsSupport(_ texts: [String?]) -> Bool {
        let joined = texts.compactMap { $0 }.joined(separator: " ").lowercased()
            .replacingOccurrences(of: "’", with: "'")
        guard !joined.isEmpty else { return false }
        return phrases.contains { joined.contains($0) }
    }

    static let helplineDirectory = URL(string: "https://findahelpline.com")!
}

/// Shown when a written entry suggests someone may be struggling, and from Settings.
struct SupportView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Image(systemName: "heart.circle.fill")
                        .font(.system(size: 52))
                        .foregroundStyle(Theme.coral)
                    Text("You don't have to carry this alone.")
                        .font(.serif(.largeTitle))
                    Text("Some of what you wrote sounds really painful. If you're thinking about suicide or hurting yourself, please reach out to someone now. Talking to a trained person can help.")
                        .font(.body)

                    VStack(spacing: 12) {
                        Button {
                            if let url = URL(string: "tel:988") { openURL(url) }
                        } label: {
                            Label("Call 988 (US)", systemImage: "phone.fill")
                        }
                        .buttonStyle(PrimaryButtonStyle(color: Theme.coral, textColor: Color(hex: 0x1A0F0B)))

                        Button {
                            if let url = URL(string: "sms:988") { openURL(url) }
                        } label: {
                            Label("Text 988 (US)", systemImage: "message.fill")
                        }
                        .buttonStyle(PrimaryButtonStyle())

                        Button {
                            openURL(Safety.helplineDirectory)
                        } label: {
                            Label("Find a helpline in your country", systemImage: "globe")
                        }
                        .buttonStyle(PrimaryButtonStyle(color: Theme.raised, textColor: Theme.ink))
                    }

                    Text("If you are in immediate danger, call your local emergency number (911 in the US, 112 in the EU, 999 in the UK).")
                        .font(.subheadline.weight(.semibold))

                    Text("Ownworth is a self-reflection tool and can't respond to emergencies. Your entry has been saved privately on this iPhone and hasn't been shared with anyone.")
                        .font(.footnote)
                        .foregroundStyle(Theme.mute)
                }
                .padding(24)
            }
            .background(Theme.canvas)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("Close") { dismiss() } }
            }
        }
    }
}
