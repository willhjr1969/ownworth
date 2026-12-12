import SwiftUI
import SwiftData

/// Every check-in, newest first, searchable.
struct HistoryView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \CheckIn.date, order: .reverse) private var entries: [CheckIn]
    @State private var search = ""

    private struct MonthGroup: Identifiable {
        let id: String
        let entries: [CheckIn]
    }

    private var filtered: [CheckIn] {
        let q = search.trimmingCharacters(in: .whitespaces)
        guard !q.isEmpty else { return entries }
        return entries.filter { e in
            let haystack = ([e.feeling, e.note, e.intention, e.intentionValue, e.prompt].compactMap { $0 } + e.wins + e.contexts)
                .joined(separator: " ")
            return haystack.localizedCaseInsensitiveContains(q)
        }
    }

    private var groups: [MonthGroup] {
        var order: [String] = []
        var map: [String: [CheckIn]] = [:]
        for e in filtered {
            let key = e.date.formatted(.dateTime.month(.wide).year())
            if map[key] == nil { order.append(key) }
            map[key, default: []].append(e)
        }
        return order.map { MonthGroup(id: $0, entries: map[$0] ?? []) }
    }

    var body: some View {
        List {
            if entries.isEmpty {
                ContentUnavailableView("No entries yet",
                                       systemImage: "book.closed",
                                       description: Text("Your morning intentions, check-ins and evening reflections will collect here."))
                    .listRowBackground(Color.clear)
            } else if filtered.isEmpty {
                ContentUnavailableView.search(text: search)
                    .listRowBackground(Color.clear)
            }
            ForEach(groups) { group in
                Section(group.id) {
                    ForEach(group.entries) { entry in
                        NavigationLink {
                            EntryDetailView(entry: entry)
                        } label: {
                            EntryRow(entry: entry)
                        }
                    }
                    .onDelete { idx in
                        for i in idx { context.delete(group.entries[i]) }
                        try? context.save()
                    }
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(Theme.canvas)
        .navigationTitle("Journal")
        .searchable(text: $search, prompt: "Search feelings, notes and wins")
    }
}

struct EntryRow: View {
    let entry: CheckIn

    private var symbol: String {
        switch entry.kind {
        case .morning: "sunrise.fill"
        case .evening: "moon.stars.fill"
        case .moment: "heart.text.square.fill"
        }
    }

    private var title: String {
        switch entry.kind {
        case .morning: entry.intentionValue.map { L("Intention: %@", tr($0)) } ?? L("Morning intention")
        case .evening: entry.feeling.map { L("Evening · %@", tr($0)) } ?? L("Evening reflection")
        case .moment: entry.feeling.map(tr) ?? L("Check-in")
        }
    }

    private var snippet: String? {
        entry.note ?? entry.intention ?? entry.wins.first
    }

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: symbol)
                .foregroundStyle(entry.quadrant?.color ?? (entry.kind == .morning ? Theme.gold : Theme.coral))
                .frame(width: 26)
            VStack(alignment: .leading, spacing: 3) {
                Text(title).font(.headline)
                if let snippet {
                    Text(snippet).font(.subheadline).foregroundStyle(Theme.mute).lineLimit(2)
                }
                Text(entry.date.formatted(.dateTime.weekday(.abbreviated).day().hour().minute()))
                    .font(.caption)
                    .foregroundStyle(Theme.mute)
            }
        }
        .padding(.vertical, 2)
    }
}

struct EntryDetailView: View {
    let entry: CheckIn
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var confirmDelete = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text(entry.date.formatted(date: .complete, time: .shortened))
                    .font(.subheadline)
                    .foregroundStyle(Theme.mute)

                if let feeling = entry.feeling, let q = entry.quadrant {
                    HStack(spacing: 12) {
                        Circle().fill(q.gradient).frame(width: 40, height: 40)
                        VStack(alignment: .leading) {
                            Text(tr(feeling)).font(.serif(.title))
                            Text(q.subtitle).font(.subheadline).foregroundStyle(Theme.mute)
                        }
                    }
                }

                if let value = entry.intentionValue {
                    labelled("Word for the day", tr(value))
                }
                if let intention = entry.intention {
                    labelled("Intention", intention)
                }
                if !entry.contexts.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Shaped by").font(.caption.weight(.semibold)).foregroundStyle(Theme.accentInk)
                        FlowLayout(spacing: 8) {
                            ForEach(entry.contexts, id: \.self) { c in
                                Text(tr(c)).font(.subheadline)
                                    .padding(.horizontal, 12).padding(.vertical, 6)
                                    .background(Theme.raised, in: Capsule())
                            }
                        }
                    }
                }
                if !entry.wins.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Wins").font(.caption.weight(.semibold)).foregroundStyle(Theme.accentInk)
                        ForEach(entry.wins, id: \.self) { w in
                            Label(w, systemImage: "checkmark.seal")
                        }
                    }
                }
                if let note = entry.note {
                    VStack(alignment: .leading, spacing: 8) {
                        if let prompt = entry.prompt {
                            Text(prompt).font(.serif(.headline)).foregroundStyle(Theme.mute)
                        }
                        Text(note).font(.serif(.body, weight: .regular)).lineSpacing(5)
                    }
                    .card()
                }
            }
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(Theme.canvas)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            Button(role: .destructive) { confirmDelete = true } label: { Image(systemName: "trash") }
                .accessibilityLabel("Delete entry")
        }
        .confirmationDialog("Delete this entry?", isPresented: $confirmDelete, titleVisibility: .visible) {
            Button("Delete", role: .destructive) {
                context.delete(entry)
                try? context.save()
                dismiss()
            }
        }
    }

    private func labelled(_ label: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(L(label)).font(.caption.weight(.semibold)).foregroundStyle(Theme.accentInk)
            Text(value).font(.title3)
        }
    }
}
