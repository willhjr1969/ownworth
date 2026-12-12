import SwiftUI
import SwiftData

// MARK: - Worth Vault

struct WorthVaultView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \VaultItem.date, order: .reverse) private var items: [VaultItem]
    @State private var adding = false
    @State private var opening = false

    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Your low days will try to convince you that you've never done anything right. This is the evidence that says otherwise.")
                        .font(.serif(.body, weight: .regular))
                    Button {
                        opening = true
                    } label: {
                        Label("Open the vault", systemImage: "sparkles")
                    }
                    .buttonStyle(PrimaryButtonStyle(color: Theme.coral, textColor: Color(hex: 0x1A0F0B)))
                    .disabled(items.isEmpty)
                }
                .padding(.vertical, 6)
            }
            .listRowBackground(Theme.surface)

            if items.isEmpty {
                Section {
                    ContentUnavailableView("Your vault is empty",
                                           systemImage: "lock.shield",
                                           description: Text("Add a win, a kind thing someone said, or a strength you're proud of. Evening reflections can add your wins automatically."))
                }
            }

            ForEach(VaultKind.allCases) { kind in
                let group = items.filter { $0.kind == kind }
                if !group.isEmpty {
                    Section(kind.title) {
                        ForEach(group) { item in
                            VStack(alignment: .leading, spacing: 4) {
                                Text(item.text)
                                HStack {
                                    if let s = item.source, !s.isEmpty { Text("— \(s)") }
                                    Text(item.date.formatted(date: .abbreviated, time: .omitted))
                                }
                                .font(.caption)
                                .foregroundStyle(Theme.mute)
                            }
                            .padding(.vertical, 2)
                        }
                        .onDelete { idx in
                            for i in idx { context.delete(group[i]) }
                            try? context.save()
                        }
                    }
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(Theme.canvas)
        .navigationTitle("Worth Vault")
        .toolbar {
            Button { adding = true } label: { Image(systemName: "plus") }
                .accessibilityLabel("Add to vault")
        }
        .sheet(isPresented: $adding) { AddVaultItemView() }
        .fullScreenCover(isPresented: $opening) { VaultShuffleView(items: items.shuffled()) }
    }
}

struct AddVaultItemView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var kind: VaultKind = .win
    @State private var text = ""
    @State private var source = ""

    var body: some View {
        NavigationStack {
            Form {
                Picker("Type", selection: $kind) {
                    ForEach(VaultKind.allCases) { k in Label(k.title, systemImage: k.symbol).tag(k) }
                }
                .pickerStyle(.navigationLink)
                Section {
                    TextField(kind.placeholder, text: $text, axis: .vertical).lineLimit(3...8)
                    if kind == .kindWords {
                        TextField("Who said it? (optional)", text: $source)
                    }
                }
            }
            .navigationTitle("Add to vault")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let t = text.trimmingCharacters(in: .whitespacesAndNewlines)
                        context.insert(VaultItem(kind: kind, text: t, source: source.isEmpty ? nil : source))
                        context.insert(PracticeLog(kind: .vault, minutes: 1))
                        try? context.save()
                        dismiss()
                        Encourager.shared.celebrate()
                    }
                    .disabled(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
}

/// Full-screen, one piece of evidence at a time.
struct VaultShuffleView: View {
    let items: [VaultItem]
    @Environment(\.dismiss) private var dismiss
    @State private var index = 0

    var body: some View {
        ZStack {
            SkyView(date: .now, glow: 1).ignoresSafeArea()
            Color.black.opacity(0.3).ignoresSafeArea()
            if !items.isEmpty {
                let item = items[index % items.count]
                VStack(spacing: 18) {
                    Spacer()
                    Label(item.kind.title, systemImage: item.kind.symbol)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.white.opacity(0.8))
                    Text(item.text)
                        .font(.serif(.largeTitle, weight: .regular))
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.white)
                        .padding(.horizontal, 28)
                        .id(index)
                        .transition(.opacity.combined(with: .scale(scale: 0.96)))
                    if let s = item.source, !s.isEmpty {
                        Text("— \(s)").foregroundStyle(.white.opacity(0.8))
                    }
                    Text(item.date.formatted(date: .long, time: .omitted))
                        .font(.caption).foregroundStyle(.white.opacity(0.6))
                    Spacer()
                    Text("Tap for the next one").font(.footnote).foregroundStyle(.white.opacity(0.7))
                        .padding(.bottom, 30)
                }
            }
        }
        .contentShape(Rectangle())
        .onTapGesture { withAnimation(.easeInOut(duration: 0.4)) { index += 1 } }
        .sensoryFeedback(.selection, trigger: index)
        .overlay(alignment: .topTrailing) {
            Button { dismiss() } label: {
                Image(systemName: "xmark")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(width: 44, height: 44)
                    .background(.ultraThinMaterial, in: Circle())
            }
            .padding()
            .accessibilityLabel("Close")
        }
    }
}

// MARK: - Affirmations

struct AffirmationLibraryView: View {
    @Environment(Store.self) private var store
    @AppStorage("favouriteAffirmations") private var favouritesRaw = ""
    @State private var showPaywall = false

    private var favourites: [String] { favouritesRaw.split(separator: "\n").map(String.init) }

    var body: some View {
        ScrollView {
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                if !favourites.isEmpty {
                    NavigationLink {
                        AffirmationDeckView(title: "Favourites", lines: favourites)
                    } label: {
                        tile("Favourites", symbol: "heart.fill", locked: false)
                    }
                }
                ForEach(Library.affirmationSets) { set in
                    let locked = !set.isFree && !store.hasPlus
                    if locked {
                        Button { showPaywall = true } label: { tile(set.title, symbol: set.symbol, locked: true) }
                    } else {
                        NavigationLink {
                            AffirmationDeckView(title: set.title, lines: set.lines)
                        } label: {
                            tile(set.title, symbol: set.symbol, locked: false)
                        }
                    }
                }
            }
            .buttonStyle(.plain)
            .padding(16)
        }
        .background(Theme.canvas)
        .navigationTitle("Affirmations")
        .sheet(isPresented: $showPaywall) { PaywallView() }
    }

    private func tile(_ title: String, symbol: String, locked: Bool) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Image(systemName: symbol).font(.title2)
                Spacer()
                if locked { Image(systemName: "lock.fill").font(.footnote) }
            }
            Spacer(minLength: 30)
            Text(title).font(.serif(.title3)).multilineTextAlignment(.leading)
        }
        .foregroundStyle(.white)
        .padding(16)
        .frame(maxWidth: .infinity, minHeight: 150, alignment: .leading)
        .background(
            LinearGradient(colors: locked ? [Color(hex: 0x4A4740), Color(hex: 0x26241F)] : [Color(hex: 0x2C3632), Theme.evergreen],
                           startPoint: .topLeading, endPoint: .bottomTrailing),
            in: RoundedRectangle(cornerRadius: 24, style: .continuous))
    }
}

/// Vertical, full-height pages, one affirmation each.
struct AffirmationDeckView: View {
    let title: String
    let lines: [String]
    @Environment(\.modelContext) private var context
    @AppStorage("favouriteAffirmations") private var favouritesRaw = ""
    @State private var logged = false

    private func isFavourite(_ line: String) -> Bool { favouritesRaw.split(separator: "\n").map(String.init).contains(line) }

    private func toggleFavourite(_ line: String) {
        var list = favouritesRaw.split(separator: "\n").map(String.init)
        if let i = list.firstIndex(of: line) { list.remove(at: i) } else { list.append(line) }
        favouritesRaw = list.joined(separator: "\n")
    }

    var body: some View {
        GeometryReader { geo in
            ScrollView(.vertical) {
                LazyVStack(spacing: 0) {
                    ForEach(lines, id: \.self) { line in
                        ZStack {
                            SkyView(date: .now, glow: 0.7)
                            Color.black.opacity(0.22)
                            VStack(spacing: 28) {
                                Spacer()
                                Text(line)
                                    .font(.serif(.largeTitle, weight: .regular))
                                    .multilineTextAlignment(.center)
                                    .foregroundStyle(.white)
                                    .padding(.horizontal, 30)
                                HStack(spacing: 28) {
                                    Button { toggleFavourite(line) } label: {
                                        Image(systemName: isFavourite(line) ? "heart.fill" : "heart")
                                            .font(.title2)
                                            .frame(width: 50, height: 50)
                                            .background(.ultraThinMaterial, in: Circle())
                                    }
                                    .accessibilityLabel(isFavourite(line) ? "Remove from favourites" : "Add to favourites")
                                    .sensoryFeedback(.impact(weight: .light), trigger: isFavourite(line))
                                    ShareLink(item: AffirmationCardItem(line: line), preview: SharePreview(line)) {
                                        Image(systemName: "square.and.arrow.up")
                                            .font(.title2)
                                            .frame(width: 50, height: 50)
                                            .background(.ultraThinMaterial, in: Circle())
                                    }
                                }
                                .foregroundStyle(.white)
                                Spacer()
                                Text("Swipe up").font(.footnote).foregroundStyle(.white.opacity(0.6)).padding(.bottom, 40)
                            }
                        }
                        .frame(width: geo.size.width, height: geo.size.height)
                        .clipped()
                    }
                }
                .scrollTargetLayout()
            }
            .scrollTargetBehavior(.paging)
            .scrollIndicators(.hidden)
        }
        .ignoresSafeArea()
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.hidden, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .task {
            // Counts as a practice after a mindful minute with the deck.
            try? await Task.sleep(for: .seconds(45))
            guard !Task.isCancelled, !logged else { return }
            logged = true
            context.insert(PracticeLog(kind: .affirmations, minutes: 1))
            try? context.save()
        }
    }
}
