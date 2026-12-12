import SwiftUI
import PhotosUI
import CoreImage
import UniformTypeIdentifiers

// MARK: - The signature

enum QuoteHeader: String, CaseIterable, Identifiable {
    case signature, name, none
    var id: String { rawValue }
    var title: String {
        switch self {
        case .signature: "My signature"
        case .name: "My name"
        case .none: "Nothing"
        }
    }
}

enum SignatureStore {
    static let styleKey = "cardStyle"
    static let nameKey = "cardName"

    private static var url: URL {
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir.appendingPathComponent("card-signature.png")
    }

    static func load() -> UIImage? {
        guard let data = try? Data(contentsOf: url) else { return nil }
        return UIImage(data: data)
    }

    static func save(_ image: UIImage) {
        try? image.pngData()?.write(to: url, options: .atomic)
    }

    static func clear() {
        try? FileManager.default.removeItem(at: url)
    }

    /// Turns a photo of dark ink on light paper into white ink on a transparent background.
    static func extractInk(from image: UIImage) -> UIImage? {
        guard let input = CIImage(image: image) else { return nil }
        let boosted = input.applyingFilter("CIColorControls", parameters: [
            kCIInputSaturationKey: 0,
            kCIInputContrastKey: 2.2,
            kCIInputBrightnessKey: 0.12
        ])
        let inverted = boosted.applyingFilter("CIColorInvert")
        let mask = inverted.applyingFilter("CIMaskToAlpha")
        let context = CIContext()
        guard let cg = context.createCGImage(mask, from: mask.extent) else { return nil }
        return trimmed(UIImage(cgImage: cg))
    }

    /// Crops away empty transparent margins so the signature fills the card nicely.
    private static func trimmed(_ image: UIImage) -> UIImage {
        guard let cg = image.cgImage,
              let data = cg.dataProvider?.data,
              let bytes = CFDataGetBytePtr(data) else { return image }
        let w = cg.width, h = cg.height, bpr = cg.bytesPerRow, bpp = cg.bitsPerPixel / 8
        guard bpp >= 4 else { return image }
        var minX = w, minY = h, maxX = 0, maxY = 0
        let step = max(1, min(w, h) / 400)
        for y in stride(from: 0, to: h, by: step) {
            for x in stride(from: 0, to: w, by: step) where bytes[y * bpr + x * bpp + 3] > 40 {
                minX = min(minX, x); maxX = max(maxX, x)
                minY = min(minY, y); maxY = max(maxY, y)
            }
        }
        guard maxX > minX, maxY > minY else { return image }
        let pad = 12
        let rect = CGRect(x: max(0, minX - pad), y: max(0, minY - pad),
                          width: min(w, maxX + pad) - max(0, minX - pad),
                          height: min(h, maxY + pad) - max(0, minY - pad))
        guard let cropped = cg.cropping(to: rect) else { return image }
        return UIImage(cgImage: cropped)
    }
}

// MARK: - The card

/// A portrait 1080×1350 card (rendered at 3×): your signature or name, then the affirmation.
struct AffirmationShareCard: View {
    let line: String
    var style: QuoteHeader = .none
    var name: String = ""
    var signature: UIImage? = nil

    var body: some View {
        ZStack {
            SkyView(date: .now, glow: 1)
            LinearGradient(colors: [.black.opacity(0.25), .clear], startPoint: .top, endPoint: .center)
            VStack(spacing: 34) {
                header
                    .frame(height: 120)
                Text("“\(line)”")
                    .font(.system(size: 30, weight: .regular, design: .serif))
                    .italic()
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.white)
                    .shadow(color: .black.opacity(0.25), radius: 6, y: 2)
                    .padding(.horizontal, 34)
                    .minimumScaleFactor(0.6)
                Spacer()
            }
            .padding(.top, 44)
        }
        .frame(width: 360, height: 450)
        .clipped()
    }

    @ViewBuilder
    private var header: some View {
        switch style {
        case .signature:
            if let signature {
                Image(uiImage: signature)
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: 310, maxHeight: 120)
                    .shadow(color: .black.opacity(0.3), radius: 4, y: 2)
            } else {
                nameView
            }
        case .name:
            nameView
        case .none:
            Text("Ownworth")
                .font(.system(size: 20, weight: .semibold, design: .serif))
                .foregroundStyle(.white.opacity(0.85))
        }
    }

    private var nameView: some View {
        Text(name.isEmpty ? "Ownworth" : name)
            .font(.system(size: 40, weight: .regular, design: .serif))
            .italic()
            .foregroundStyle(.white)
            .minimumScaleFactor(0.5)
            .lineLimit(1)
            .padding(.horizontal, 24)
            .shadow(color: .black.opacity(0.3), radius: 4, y: 2)
    }
}

enum ShareCardRenderer {
    @MainActor
    static func pngData(for line: String) -> Data? {
        let d = UserDefaults.standard
        let style = QuoteHeader(rawValue: d.string(forKey: SignatureStore.styleKey) ?? "") ?? .name
        let name = d.string(forKey: SignatureStore.nameKey) ?? d.string(forKey: "name") ?? ""
        let card = AffirmationShareCard(line: line, style: style, name: name,
                                        signature: style == .signature ? SignatureStore.load() : nil)
        let renderer = ImageRenderer(content: card)
        renderer.scale = 3
        return renderer.uiImage?.pngData()
    }
}

/// Shareable item that renders the personalised card only when the person actually shares.
struct AffirmationCardItem: Transferable {
    let line: String

    static var transferRepresentation: some TransferRepresentation {
        DataRepresentation(exportedContentType: .png) { item in
            await MainActor.run { ShareCardRenderer.pngData(for: item.line) } ?? Data()
        }
    }
}

// MARK: - Settings screen

struct QuoteCardSettingsView: View {
    @AppStorage(SignatureStore.styleKey) private var styleRaw = QuoteHeader.name.rawValue
    @AppStorage(SignatureStore.nameKey) private var cardName = ""
    @AppStorage("name") private var firstName = ""
    @State private var pick: PhotosPickerItem?
    @State private var signature: UIImage? = SignatureStore.load()
    @State private var working = false

    private var style: QuoteHeader { QuoteHeader(rawValue: styleRaw) ?? .name }

    var body: some View {
        Form {
            Section {
                HStack {
                    Spacer()
                    AffirmationShareCard(line: "I don't have to be fearless to be brave.",
                                         style: style, name: cardName.isEmpty ? firstName : cardName,
                                         signature: signature)
                        .scaleEffect(0.62)
                        .frame(width: 224, height: 280)
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    Spacer()
                }
                .listRowBackground(Color.clear)
            } footer: {
                Text("Every affirmation you share becomes a card like this, ready for Messages, Instagram or your lock screen.")
            }

            Section {
                Picker("Show", selection: $styleRaw) {
                    ForEach(QuoteHeader.allCases) { Text(L($0.title)).tag($0.rawValue) }
                }
                .pickerStyle(.segmented)

                if style == .name {
                    TextField("Name to show", text: $cardName, prompt: Text(firstName.isEmpty ? L("Your name") : firstName))
                        .textContentType(.name)
                }

                if style == .signature {
                    PhotosPicker(selection: $pick, matching: .images) {
                        Label(L(signature == nil ? "Choose a photo of your signature" : "Replace signature"), systemImage: "signature")
                    }
                    if working { ProgressView() }
                    if signature != nil {
                        Button("Remove signature", role: .destructive) {
                            SignatureStore.clear()
                            signature = nil
                        }
                    }
                }
            } header: {
                Text("At the top of your cards")
            } footer: {
                if style == .signature {
                    Text("Sign in dark ink on plain white paper, take a well-lit photo, and Ownworth will turn it into a clean white signature. A screenshot of a signature logo on a white background works too. It stays on this iPhone.") + Text(verbatim: " ") + Text("Only use your own signature or a name you have the right to use.")
                }
            }
        }
        .navigationTitle("Quote cards")
        .onChange(of: pick) { _, item in
            guard let item else { return }
            working = true
            Task {
                if let data = try? await item.loadTransferable(type: Data.self),
                   let image = UIImage(data: data),
                   let ink = SignatureStore.extractInk(from: image) {
                    SignatureStore.save(ink)
                    signature = ink
                }
                working = false
                pick = nil
            }
        }
    }
}
