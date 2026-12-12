import WidgetKit
import SwiftUI

// MARK: - Data

struct RiseEntry: TimelineEntry {
    let date: Date
    let streak: Int
    let affirmation: String
    let morning: Bool
    let practice: Bool
    let evening: Bool
}

private enum Shared {
    static var defaults: UserDefaults? {
        let group = Bundle.main.object(forInfoDictionaryKey: "RiseAppGroup") as? String ?? "group.com.williehouston.ownworth"
        return UserDefaults(suiteName: group)
    }

    static let fallback = [
        "I can be a work in progress and still be worthy of respect.",
        "My mistakes are information, not a verdict on who I am.",
        "I am allowed to take up space.",
        "Progress, not perfection, is the goal.",
        "My worth is not up for negotiation.",
        "This is a hard moment, and hard moments pass.",
        "I deserve the same patience I give others."
    ]

    static let fallbackES = [
        "Puedo estar en proceso y aun así merecer respeto.",
        "Mis errores son información, no un veredicto sobre quién soy.",
        "Tengo derecho a ocupar mi espacio.",
        "La meta es el progreso, no la perfección.",
        "Mi valor no está en negociación.",
        "Este es un momento difícil, y los momentos difíciles pasan.",
        "Merezco la misma paciencia que les doy a los demás."
    ]

    static func entry(at date: Date) -> RiseEntry {
        let cal = Calendar.current
        let d = defaults
        let savedDay = Date(timeIntervalSince1970: d?.double(forKey: "w.day") ?? 0)
        let isToday = cal.isDate(savedDay, inSameDayAs: date)
        let isYesterday = cal.isDate(savedDay, inSameDayAs: cal.date(byAdding: .day, value: -1, to: date) ?? date)
        let streak = (isToday || isYesterday) ? (d?.integer(forKey: "w.streak") ?? 0) : 0
        let index = (cal.ordinality(of: .day, in: .era, for: date) ?? 0) % fallback.count
        let spanish = (Bundle.main.preferredLocalizations.first ?? "en").hasPrefix("es")
        let base = spanish ? fallbackES[index] : fallback[index]
        let affirmation = isToday ? (d?.string(forKey: "w.affirmation") ?? base) : base
        return RiseEntry(date: date,
                         streak: streak,
                         affirmation: affirmation,
                         morning: isToday && (d?.bool(forKey: "w.morning") ?? false),
                         practice: isToday && (d?.bool(forKey: "w.practice") ?? false),
                         evening: isToday && (d?.bool(forKey: "w.evening") ?? false))
    }
}

struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> RiseEntry {
        RiseEntry(date: .now, streak: 5, affirmation: Shared.fallback[0], morning: true, practice: true, evening: false)
    }

    func getSnapshot(in context: Context, completion: @escaping (RiseEntry) -> Void) {
        completion(context.isPreview ? placeholder(in: context) : Shared.entry(at: .now))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<RiseEntry>) -> Void) {
        // One entry per hour so the sky follows the time of day; refresh after midnight.
        let cal = Calendar.current
        let now = Date.now
        var entries: [RiseEntry] = [Shared.entry(at: now)]
        if let nextHour = cal.nextDate(after: now, matching: DateComponents(minute: 0), matchingPolicy: .nextTime) {
            for h in 0..<12 {
                if let t = cal.date(byAdding: .hour, value: h, to: nextHour) { entries.append(Shared.entry(at: t)) }
            }
        }
        let refresh = cal.date(byAdding: .hour, value: 12, to: now) ?? now
        completion(Timeline(entries: entries, policy: .after(refresh)))
    }
}

// MARK: - Look

private extension Color {
    init(hex: UInt32) {
        self.init(.sRGB, red: Double((hex >> 16) & 0xFF) / 255, green: Double((hex >> 8) & 0xFF) / 255, blue: Double(hex & 0xFF) / 255)
    }
}

private struct Sky {
    let top: Color, bottom: Color, hill: Color, light: Bool, night: Bool

    init(_ date: Date) {
        switch Calendar.current.component(.hour, from: date) {
        case 5..<9: self.init(top: Color(hex: 0x3E4C7E), bottom: Color(hex: 0xF4B393), hill: Color(hex: 0x24302B), light: true, night: false)
        case 9..<17: self.init(top: Color(hex: 0x5D9CC4), bottom: Color(hex: 0xC4E2EA), hill: Color(hex: 0x24302B), light: false, night: false)
        case 17..<20: self.init(top: Color(hex: 0x45305F), bottom: Color(hex: 0xF29E6A), hill: Color(hex: 0x1E3A34), light: true, night: false)
        default: self.init(top: Color(hex: 0x070D22), bottom: Color(hex: 0x24385A), hill: Color(hex: 0x0E211C), light: true, night: true)
        }
    }

    init(top: Color, bottom: Color, hill: Color, light: Bool, night: Bool) {
        self.top = top; self.bottom = bottom; self.hill = hill; self.light = light; self.night = night
    }
}

private struct SkyBackground: View {
    let date: Date
    @Environment(\.widgetFamily) private var family

    var body: some View {
        if family == .accessoryRectangular {
            Color.clear
        } else {
            let sky = Sky(date)
            GeometryReader { geo in
                let w = geo.size.width, h = geo.size.height
                ZStack {
                    LinearGradient(colors: [sky.top, sky.bottom], startPoint: .top, endPoint: .bottom)
                    Circle()
                        .fill(sky.night ? Color(hex: 0xF6F1E3) : Color(hex: 0xC9A46A))
                        .frame(width: h * 0.32, height: h * 0.32)
                        .shadow(color: (sky.night ? Color.white : Color(hex: 0xFFB08F)).opacity(0.7), radius: 16)
                        .position(x: w * 0.78, y: h * 0.42)
                    Path { p in
                        p.move(to: CGPoint(x: 0, y: h * 0.82))
                        p.addCurve(to: CGPoint(x: w, y: h * 0.74),
                                   control1: CGPoint(x: w * 0.35, y: h * 0.66),
                                   control2: CGPoint(x: w * 0.65, y: h * 0.92))
                        p.addLine(to: CGPoint(x: w, y: h))
                        p.addLine(to: CGPoint(x: 0, y: h))
                        p.closeSubpath()
                    }
                    .fill(sky.hill)
                }
            }
        }
    }
}

private struct MiniRings: View {
    let entry: RiseEntry
    var body: some View {
        HStack(spacing: 5) {
            dot(entry.morning, Color(hex: 0xD9BC82))
            dot(entry.practice, Color(hex: 0x9DAFA3))
            dot(entry.evening, Color(hex: 0xC9A46A))
        }
    }
    private func dot(_ on: Bool, _ c: Color) -> some View {
        Circle()
            .fill(on ? c : c.opacity(0.25))
            .frame(width: 9, height: 9)
    }
}

struct RiseWidgetView: View {
    let entry: RiseEntry
    @Environment(\.widgetFamily) private var family

    var body: some View {
        let sky = Sky(entry.date)
        let ink: Color = sky.light ? .white : Color(hex: 0x121A17)
        switch family {
        case .accessoryRectangular:
            VStack(alignment: .leading, spacing: 2) {
                Text(entry.streak > 0 ? "Ownworth · \(entry.streak)-day streak" : "Ownworth")
                    .font(.caption2.weight(.semibold))
                Text(entry.affirmation)
                    .font(.system(.caption, design: .serif))
                    .lineLimit(3)
            }
        case .systemMedium:
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    MiniRings(entry: entry)
                    Spacer()
                    if entry.streak > 0 {
                        Text("\(entry.streak)-day streak").font(.caption.weight(.semibold))
                    }
                }
                Spacer(minLength: 0)
                Text(entry.affirmation)
                    .font(.system(.headline, design: .serif, weight: .semibold))
                    .lineLimit(3)
                    .minimumScaleFactor(0.8)
                    .frame(maxWidth: 230, alignment: .leading)
                    .shadow(color: .black.opacity(sky.light ? 0.25 : 0), radius: 4)
                Spacer(minLength: 18)
            }
            .foregroundStyle(ink)
        default:
            VStack(alignment: .leading, spacing: 4) {
                MiniRings(entry: entry)
                Spacer(minLength: 0)
                Text("\(entry.streak)")
                    .font(.system(size: 40, weight: .semibold, design: .serif))
                    .contentTransition(.numericText())
                Text("day streak")
                    .font(.caption.weight(.semibold))
                Spacer(minLength: 14)
            }
            .foregroundStyle(ink)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

// MARK: - Widget

struct RiseWidget: Widget {
    let kind = "RiseWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            RiseWidgetView(entry: entry)
                .containerBackground(for: .widget) { SkyBackground(date: entry.date) }
                .widgetURL(URL(string: entry.morning ? "ownworth://checkin" : "ownworth://morning"))
        }
        .configurationDisplayName("Ownworth Daily")
        .description("Your affirmation, streak and today's rings, under a sky that follows the time of day.")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryRectangular])
    }
}

@main
struct RiseWidgetBundle: WidgetBundle {
    var body: some Widget {
        RiseWidget()
    }
}
