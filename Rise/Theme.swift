import SwiftUI
import UIKit

// MARK: - Colours

enum Theme {
    // "Midnight & Champagne": obsidian, warm ivory, and gold used sparingly.
    static let evergreen = Color(hex: 0x121A17)   // obsidian, primary surfaces & buttons
    static let pine = Color(hex: 0x24302B)
    static let sage = Color(hex: 0x9DAFA3)
    static let coral = Color(hex: 0xC9A46A)       // champagne, the signature accent
    static let gold = Color(hex: 0xD9BC82)
    static let dusk = Color(hex: 0x7F86A8)
    static let ivory = Color(hex: 0xF7F3EA)

    static let canvas = Color.dynamic(light: 0xF7F3EA, dark: 0x0A0D0C)
    static let surface = Color.dynamic(light: 0xFFFDF8, dark: 0x131816)
    static let raised = Color.dynamic(light: 0xF0EADD, dark: 0x1B211F)
    static let ink = Color.dynamic(light: 0x17191A, dark: 0xF2EDE2)
    static let mute = Color.dynamic(light: 0x6B665C, dark: 0xA8A396)
    static let line = Color.dynamic(light: 0xE7E0D1, dark: 0x29302C)
    static let accentInk = Color.dynamic(light: 0x7D5E27, dark: 0xDCC08A)

    /// Brushed-champagne gradient for signature moments (primary CTAs, badges, rings).
    static let champagne = LinearGradient(colors: [Color(hex: 0xE8D3A2), Color(hex: 0xC9A46A), Color(hex: 0xA9864E)],
                                          startPoint: .topLeading, endPoint: .bottomTrailing)
    /// Hairline used on cards: brighter at the top edge, like light catching a bevel.
    static let hairline = LinearGradient(colors: [Color.white.opacity(0.14), Color.white.opacity(0.02)],
                                         startPoint: .top, endPoint: .bottom)
}

extension Color {
    init(hex: UInt32, opacity: Double = 1) {
        self.init(.sRGB,
                  red: Double((hex >> 16) & 0xFF) / 255,
                  green: Double((hex >> 8) & 0xFF) / 255,
                  blue: Double(hex & 0xFF) / 255,
                  opacity: opacity)
    }

    static func dynamic(light: UInt32, dark: UInt32) -> Color {
        Color(uiColor: UIColor { traits in
            UIColor(hex: traits.userInterfaceStyle == .dark ? dark : light)
        })
    }
}

extension UIColor {
    convenience init(hex: UInt32) {
        self.init(red: CGFloat((hex >> 16) & 0xFF) / 255,
                  green: CGFloat((hex >> 8) & 0xFF) / 255,
                  blue: CGFloat(hex & 0xFF) / 255,
                  alpha: 1)
    }
}

// MARK: - Type

extension Font {
    /// New York, Apple's serif, scaled with Dynamic Type.
    static func serif(_ style: Font.TextStyle, weight: Font.Weight = .regular) -> Font {
        .system(style, design: .serif, weight: weight)
    }
}

/// Small, tracked, uppercase label: the "eyebrow" used above sections and cards.
struct Eyebrow: View {
    let text: String
    var body: some View {
        Text(L(text).uppercased())
            .font(.caption2.weight(.semibold))
            .tracking(1.6)
            .foregroundStyle(Theme.accentInk)
    }
}

/// A thin champagne rule with a centred diamond, for elegant section breaks.
struct OrnamentRule: View {
    var body: some View {
        HStack(spacing: 10) {
            Rectangle().fill(Theme.coral.opacity(0.45)).frame(height: 0.5)
            Image(systemName: "diamond.fill").font(.system(size: 5)).foregroundStyle(Theme.coral)
            Rectangle().fill(Theme.coral.opacity(0.45)).frame(height: 0.5)
        }
        .accessibilityHidden(true)
    }
}

// MARK: - Surfaces & buttons

struct CardStyle: ViewModifier {
    var padding: CGFloat = 20
    func body(content: Content) -> some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.surface, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).strokeBorder(Theme.line, lineWidth: 0.75))
            .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).strokeBorder(Theme.hairline, lineWidth: 0.75))
            .shadow(color: .black.opacity(0.05), radius: 1, x: 0, y: 1)
            .shadow(color: .black.opacity(0.07), radius: 24, x: 0, y: 14)
    }
}

extension View {
    func card(padding: CGFloat = 20) -> some View { modifier(CardStyle(padding: padding)) }
}

struct PrimaryButtonStyle: ButtonStyle {
    var color: Color = Theme.ink          // obsidian in light mode, ivory in dark mode
    var textColor: Color = Theme.canvas
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body.weight(.semibold))
            .tracking(0.4)
            .frame(maxWidth: .infinity, minHeight: 54)
            .foregroundStyle(textColor)
            .background {
                // Champagne CTAs get a brushed-metal gradient; everything else is solid.
                if color == Theme.coral { Capsule().fill(Theme.champagne) } else { Capsule().fill(color) }
            }
            .overlay(Capsule().strokeBorder(Theme.hairline, lineWidth: 0.75))
            .shadow(color: .black.opacity(0.18), radius: 14, x: 0, y: 8)
            .opacity(configuration.isPressed ? 0.85 : 1)
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

struct SecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.subheadline.weight(.semibold))
            .padding(.horizontal, 16)
            .frame(minHeight: 44)
            .foregroundStyle(Theme.ink)
            .background(Theme.raised, in: Capsule())
            .overlay(Capsule().strokeBorder(Theme.line, lineWidth: 0.75))
            .opacity(configuration.isPressed ? 0.7 : 1)
    }
}

/// A selectable pill used for values, contexts and focus areas.
struct Chip: View {
    let title: String
    var symbol: String? = nil
    let selected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                if let symbol { Image(systemName: symbol).font(.footnote) }
                Text(L(title))
            }
            .font(.subheadline.weight(.medium))
            .padding(.horizontal, 14)
            .frame(minHeight: 40)
            .foregroundStyle(selected ? Theme.canvas : Theme.ink)
            .background(selected ? Theme.ink : Theme.surface, in: Capsule())
            .overlay(Capsule().strokeBorder(selected ? Theme.coral.opacity(0.6) : Theme.line, lineWidth: 0.75))
        }
        .buttonStyle(.plain)
        .sensoryFeedback(.selection, trigger: selected)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

/// Wrapping layout for chips.
struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        var x: CGFloat = 0, y: CGFloat = 0, rowHeight: CGFloat = 0, widest: CGFloat = 0
        for view in subviews {
            let size = view.sizeThatFits(.unspecified)
            if x + size.width > maxWidth, x > 0 {
                x = 0; y += rowHeight + spacing; rowHeight = 0
            }
            x += size.width + spacing
            widest = max(widest, x - spacing)
            rowHeight = max(rowHeight, size.height)
        }
        return CGSize(width: proposal.width ?? widest, height: y + rowHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX, y = bounds.minY, rowHeight: CGFloat = 0
        for view in subviews {
            let size = view.sizeThatFits(.unspecified)
            if x + size.width > bounds.maxX, x > bounds.minX {
                x = bounds.minX; y += rowHeight + spacing; rowHeight = 0
            }
            view.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
    }
}

struct PlusBadge: View {
    var body: some View {
        Label(L("Plus").uppercased(), systemImage: "sparkle")
            .font(.caption2.weight(.bold))
            .tracking(1.2)
            .padding(.horizontal, 9)
            .padding(.vertical, 4)
            .foregroundStyle(Color(hex: 0x2B2010))
            .background(Theme.champagne, in: Capsule())
    }
}

struct SectionHeader: View {
    let title: String
    var subtitle: String? = nil
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(L(title)).font(.serif(.title2)).tracking(-0.2)
            if let subtitle {
                Text(L(subtitle)).font(.subheadline).foregroundStyle(Theme.mute)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - The living sky

/// The time of day decides the palette of every sky in the app.
enum DayPhase {
    case dawn, day, dusk, night

    init(_ date: Date) {
        let hour = Calendar.current.component(.hour, from: date)
        switch hour {
        case 5..<9: self = .dawn
        case 9..<17: self = .day
        case 17..<20: self = .dusk
        default: self = .night
        }
    }

    var greeting: String {
        switch self {
        case .dawn: L("Good morning")
        case .day: L("Good afternoon")
        case .dusk: L("Good evening")
        case .night: L("Good night")
        }
    }

    /// Nine colours for a 3×3 mesh, top row first.
    var mesh: [Color] {
        switch self {
        case .dawn:
            [Color(hex: 0x2B3A67), Color(hex: 0x3E4C7E), Color(hex: 0x56608F),
             Color(hex: 0xE59A8C), Color(hex: 0xF4B393), Color(hex: 0xC98E9A),
             Color(hex: 0xFCD9B8), Color(hex: 0xFFE7C7), Color(hex: 0xF9CDB0)]
        case .day:
            [Color(hex: 0x5D9CC4), Color(hex: 0x74AFD1), Color(hex: 0x5E97C0),
             Color(hex: 0xA9D3E2), Color(hex: 0xC4E2EA), Color(hex: 0xB2D8E6),
             Color(hex: 0xEAF3EE), Color(hex: 0xF6F3EC), Color(hex: 0xEEF2E6)]
        case .dusk:
            [Color(hex: 0x2E2350), Color(hex: 0x45305F), Color(hex: 0x332656),
             Color(hex: 0xB4526A), Color(hex: 0xE8735A), Color(hex: 0xC85C64),
             Color(hex: 0xF7B267), Color(hex: 0xFFC97A), Color(hex: 0xF29E6A)]
        case .night:
            [Color(hex: 0x070D22), Color(hex: 0x0B1430), Color(hex: 0x080F26),
             Color(hex: 0x13213F), Color(hex: 0x1B2B4A), Color(hex: 0x16243F),
             Color(hex: 0x24385A), Color(hex: 0x2E4566), Color(hex: 0x263B5C)]
        }
    }

    var hillBack: Color {
        switch self {
        case .night: Color(hex: 0x14302A)
        case .dusk: Color(hex: 0x2F4B47)
        default: Color(hex: 0x2C3632)
        }
    }

    var hillFront: Color {
        switch self {
        case .night: Color(hex: 0x0E211C)
        case .dusk: Color(hex: 0x1E3A34)
        default: Color(hex: 0x24302B)
        }
    }

    var isNight: Bool { self == .night }

    /// Whether text placed on the upper sky should be light.
    var lightText: Bool { self != .day }
}

struct SkyView: View {
    var date: Date
    /// 0…1 — the sun glows a little more as your streak grows.
    var glow: Double = 0.5
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var sunPoint: CGPoint {
        let c = Calendar.current.dateComponents([.hour, .minute], from: date)
        let hour = Double(c.hour ?? 12) + Double(c.minute ?? 0) / 60
        let t = min(max((hour - 5) / 16, 0), 1)
        return CGPoint(x: 0.14 + 0.72 * t, y: 0.72 - 0.42 * sin(.pi * t))
    }

    var body: some View {
        let phase = DayPhase(date)
        GeometryReader { geo in
            let w = geo.size.width, h = geo.size.height
            ZStack {
                MeshGradient(
                    width: 3, height: 3,
                    points: [[0, 0], [0.5, 0], [1, 0],
                             [0, 0.5], [0.55, 0.45], [1, 0.5],
                             [0, 1], [0.5, 1], [1, 1]],
                    colors: phase.mesh)

                if phase.isNight {
                    StarField()
                    Moon()
                        .frame(width: 46, height: 46)
                        .position(x: w * 0.76, y: h * 0.28)
                } else {
                    let p = sunPoint
                    let r = 34 + 10 * glow
                    Circle()
                        .fill(RadialGradient(colors: [Color(hex: 0xFFC2A1, opacity: 0.75), .clear],
                                             center: .center, startRadius: 0, endRadius: r * 3.2))
                        .frame(width: r * 6.4, height: r * 6.4)
                        .position(x: w * p.x, y: h * p.y)
                        .phaseAnimator([false, true]) { view, pulse in
                            view.scaleEffect(reduceMotion ? 1 : (pulse ? 1.06 : 0.96))
                        } animation: { _ in .easeInOut(duration: 3.5) }
                    Circle()
                        .fill(LinearGradient(colors: [Color(hex: 0xFFB08F), Theme.coral], startPoint: .top, endPoint: .bottom))
                        .frame(width: r * 2, height: r * 2)
                        .position(x: w * p.x, y: h * p.y)
                }

                HillShape(variant: 0).fill(phase.hillBack)
                HillShape(variant: 1).fill(phase.hillFront)
            }
        }
        .accessibilityHidden(true)
    }
}

struct HillShape: Shape {
    var variant: Int
    func path(in rect: CGRect) -> Path {
        let w = rect.width, h = rect.height
        var p = Path()
        if variant == 0 {
            p.move(to: CGPoint(x: 0, y: h * 0.74))
            p.addCurve(to: CGPoint(x: w * 0.55, y: h * 0.76),
                       control1: CGPoint(x: w * 0.18, y: h * 0.62),
                       control2: CGPoint(x: w * 0.36, y: h * 0.66))
            p.addCurve(to: CGPoint(x: w, y: h * 0.66),
                       control1: CGPoint(x: w * 0.74, y: h * 0.86),
                       control2: CGPoint(x: w * 0.88, y: h * 0.62))
        } else {
            p.move(to: CGPoint(x: 0, y: h * 0.9))
            p.addCurve(to: CGPoint(x: w * 0.6, y: h * 0.86),
                       control1: CGPoint(x: w * 0.2, y: h * 0.78),
                       control2: CGPoint(x: w * 0.42, y: h * 0.8))
            p.addCurve(to: CGPoint(x: w, y: h * 0.84),
                       control1: CGPoint(x: w * 0.78, y: h * 0.92),
                       control2: CGPoint(x: w * 0.9, y: h * 0.8))
        }
        p.addLine(to: CGPoint(x: w, y: h))
        p.addLine(to: CGPoint(x: 0, y: h))
        p.closeSubpath()
        return p
    }
}

struct StarField: View {
    var body: some View {
        Canvas { ctx, size in
            var seed: UInt64 = 42
            func next() -> Double {
                seed = seed &* 6364136223846793005 &+ 1442695040888963407
                return Double(seed >> 33) / Double(UInt32.max >> 1)
            }
            for _ in 0..<60 {
                let x = next() * size.width
                let y = next() * size.height * 0.6
                let r = 0.6 + next() * 1.4
                ctx.fill(Path(ellipseIn: CGRect(x: x, y: y, width: r, height: r)),
                         with: .color(.white.opacity(0.35 + next() * 0.5)))
            }
        }
    }
}

struct Moon: View {
    var body: some View {
        GeometryReader { geo in
            let s = geo.size.width
            Circle()
                .fill(Color(hex: 0xF6F1E3))
                .overlay(
                    Circle()
                        .frame(width: s * 0.9, height: s * 0.9)
                        .offset(x: s * 0.28, y: -s * 0.18)
                        .blendMode(.destinationOut)
                )
                .compositingGroup()
                .shadow(color: Color(hex: 0xF6F1E3, opacity: 0.5), radius: 14)
        }
    }
}

// MARK: - Daily rings

/// Three concentric rings: morning intention, a practice, and the evening reflection.
struct DayRings: View {
    var morning: Bool
    var practice: Bool
    var evening: Bool
    var size: CGFloat = 96
    var lineWidth: CGFloat = 10

    var body: some View {
        ZStack {
            ring(index: 0, done: morning, color: Theme.gold)
            ring(index: 1, done: practice, color: Theme.sage)
            ring(index: 2, done: evening, color: Theme.coral)
        }
        .frame(width: size, height: size)
        .animation(.spring(response: 0.8, dampingFraction: 0.8), value: [morning, practice, evening])
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Today's rings: morning \(morning ? "done" : "open"), practice \(practice ? "done" : "open"), evening \(evening ? "done" : "open")")
    }

    private func ring(index: Int, done: Bool, color: Color) -> some View {
        ZStack {
            Circle().stroke(color.opacity(0.2), lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: done ? 1 : 0.001)
                .stroke(color, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
        }
        .padding(CGFloat(index) * (lineWidth + 4))
    }
}
