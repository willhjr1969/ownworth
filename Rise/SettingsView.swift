import SwiftUI
import SwiftData
import StoreKit

struct SettingsView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @Environment(Store.self) private var store
    @Environment(AppLock.self) private var lock

    @AppStorage("name") private var name = ""
    @AppStorage(Reminders.morningKey) private var remindMorning = false
    @AppStorage(Reminders.eveningKey) private var remindEvening = false
    @AppStorage(Reminders.morningTimeKey) private var morningMinutes = 8 * 60
    @AppStorage(Reminders.eveningTimeKey) private var eveningMinutes = 20 * 60 + 30
    @AppStorage(HealthSync.enabledKey) private var healthOn = false
    @AppStorage(Encouragement.enabledKey) private var encouragementOn = true
    @AppStorage(Encouragement.middayKey) private var middayBoost = false
    @AppStorage(IntroMusic.enabledKey) private var introMusicOn = true

    @State private var exportURL: URL?
    @State private var showPaywall = false
    @State private var showManage = false
    @State private var confirmErase = false
    @State private var notificationsDenied = false
    @State private var showSupport = false
    @State private var iconName: String? = UIApplication.shared.alternateIconName

    private var version: String {
        let v = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let b = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "\(v) (\(b))"
    }

    var body: some View {
        @Bindable var lock = lock
        NavigationStack {
            Form {
                Section {
                    TextField("Your name", text: $name)
                        .textContentType(.givenName)
                }

                Section {
                    if store.hasPlus {
                        Label("Ownworth Plus is active", systemImage: "sparkle")
                            .foregroundStyle(Theme.accentInk)
                        Button("Manage or cancel subscription") { showManage = true }
                    } else {
                        Button {
                            showPaywall = true
                        } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Try Ownworth Plus free").font(.headline)
                                    Text("Every journey, deeper insights, all affirmations").font(.subheadline).foregroundStyle(Theme.mute)
                                }
                                Spacer()
                                PlusBadge()
                            }
                        }
                        .foregroundStyle(Theme.ink)
                    }
                    Button("Restore purchases") { Task { await store.restore() } }
                }

                Section {
                    Toggle("Morning intention", isOn: $remindMorning)
                    if remindMorning {
                        DatePicker("Time", selection: $morningMinutes.asTime, displayedComponents: .hourAndMinute)
                    }
                    Toggle("Evening reflection", isOn: $remindEvening)
                    if remindEvening {
                        DatePicker("Time", selection: $eveningMinutes.asTime, displayedComponents: .hourAndMinute)
                    }
                    Toggle("Play intro music", isOn: $introMusicOn)
                    Toggle("Encouragement pop-ups", isOn: $encouragementOn)
                    Toggle("Midday encouragement", isOn: $middayBoost)
                    if notificationsDenied {
                        Button("Allow notifications in Settings") {
                            if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                        }
                    }
                } header: {
                    Text("Reminders")
                } footer: {
                    Text("A different gentle prompt for each day of the week.") + Text(verbatim: " ") + Text("Short, uplifting messages that appear now and then while you use Ownworth.")
                }

                Section {
                    Toggle("Lock with \(lock.biometryName)", isOn: $lock.enabled)
                    if HealthSync.isAvailable {
                        Toggle("Save to Apple Health", isOn: $healthOn)
                    }
                } header: {
                    Text("Privacy")
                } footer: {
                    Text("Your journal lives only on this iPhone. Ownworth has no accounts, no ads and no analytics. With Apple Health on, check-ins are saved as State of Mind and breaks as Mindful Minutes.")
                }

                Section("Your data") {
                    if let exportURL {
                        ShareLink(item: exportURL) {
                            Label("Export journal", systemImage: "square.and.arrow.up")
                        }
                    } else {
                        Label("Export journal", systemImage: "square.and.arrow.up").foregroundStyle(Theme.mute)
                    }
                    Button("Delete all journal data", role: .destructive) { confirmErase = true }
                }

                Section {
                    NavigationLink { QuoteCardSettingsView() } label: {
                        Label("Quote cards with your name or signature", systemImage: "signature")
                    }
                }

                Section {
                    ForEach(AppIcon.allCases) { icon in
                        Button {
                            if icon.isPlus && !store.hasPlus { showPaywall = true; return }
                            UIApplication.shared.setAlternateIconName(icon.assetName) { error in
                                if error == nil { Task { @MainActor in iconName = icon.assetName } }
                            }
                        } label: {
                            HStack {
                                Text(L(icon.title)).foregroundStyle(Theme.ink)
                                Spacer()
                                if icon.isPlus && !store.hasPlus { PlusBadge() }
                                if iconName == icon.assetName { Image(systemName: "checkmark").foregroundStyle(Theme.coral) }
                            }
                        }
                    }
                } header: {
                    Text("App icon")
                }

                Section {
                    if let url = AppInfo.feedbackURL {
                        Link(destination: url) { Label("Send feedback", systemImage: "envelope") }
                    }
                    if let url = AppInfo.writeReviewURL {
                        Link(destination: url) { Label("Rate Ownworth on the App Store", systemImage: "star") }
                    }
                } header: {
                    Text("Help us improve")
                } footer: {
                    Text("Feedback goes straight to the developer at \(AppInfo.supportEmail).")
                }

                Section {
                    Button("Get help now") { showSupport = true }
                    Text("If you are thinking about suicide or harming yourself, call or text 988 in the US, or use findahelpline.com to find free, confidential support in your country. In an emergency, call your local emergency number.")
                        .font(.footnote)
                } header: {
                    Text("Crisis support")
                }

                Section {
                    Text("Ownworth is a self-help tool for general wellbeing. It is not a medical device, and it does not diagnose, treat, cure or prevent any condition. It is not a substitute for professional care. If you are worried about your mental health, please talk to a doctor or licensed therapist.")
                        .font(.footnote)
                    if let reviewer = AppInfo.contentReviewer {
                        Label("Content reviewed by \(reviewer)", systemImage: "checkmark.seal")
                            .font(.footnote)
                    }
                    if Speaker.hasNarration(for: "foundations-1") {
                        Label(String(format: L("Lessons narrated by %@"), AppInfo.narrator), systemImage: "waveform")
                            .font(.footnote)
                    }
                    Text("The self-worth check uses the Rosenberg Self-Esteem Scale (Rosenberg, M., 1965, Society and the Adolescent Self-Image), which is in the public domain.")
                        .font(.footnote)
                        .foregroundStyle(Theme.mute)
                    Link("Privacy policy", destination: Links.privacy)
                    Link("Terms of use", destination: Links.terms)
                    Link("Apple standard licence agreement (EULA)", destination: Links.appleEULA)
                    LabeledContent("Version", value: version)
                } header: {
                    Text("About")
                }

                #if DEBUG
                Section("Developer") {
                    Toggle("Preview Ownworth Plus", isOn: Binding(get: { store.debugOverride },
                                                              set: { store.debugOverride = $0 }))
                    Button("Replay onboarding") {
                        UserDefaults.standard.set(false, forKey: "onboarded")
                        UserDefaults.standard.set(false, forKey: "introPaywallShown")
                        dismiss()
                    }
                }
                #endif
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } }
            }
            .sheet(isPresented: $showPaywall) { PaywallView() }
            .sheet(isPresented: $showSupport) { SupportView() }
            .manageSubscriptionsSheet(isPresented: $showManage)
            .confirmationDialog("Delete everything in your journal?", isPresented: $confirmErase, titleVisibility: .visible) {
                Button("Delete all data", role: .destructive) {
                    JournalExport.eraseAll(context: context)
                    exportURL = nil
                }
            } message: {
                Text("Check-ins, reframes, your Worth Vault, self-worth checks and journey notes will be removed from this iPhone. This can't be undone.")
            }
            .task { exportURL = JournalExport.makeFile(context: context) }
            .onChange(of: remindMorning) { _, on in reminderChanged(on) }
            .onChange(of: remindEvening) { _, on in reminderChanged(on) }
            .onChange(of: middayBoost) { _, on in reminderChanged(on) }
            .onChange(of: morningMinutes) { Reminders.reschedule() }
            .onChange(of: eveningMinutes) { Reminders.reschedule() }
            .onChange(of: healthOn) { _, on in
                guard on else { return }
                Task {
                    let ok = await HealthSync.requestAccess()
                    if !ok { healthOn = false }
                }
            }
            .onChange(of: name) { Reminders.reschedule() }
        }
    }

    private func reminderChanged(_ on: Bool) {
        Task {
            if on {
                let granted = await Reminders.requestPermission()
                if !granted {
                    notificationsDenied = true
                    remindMorning = false
                    remindEvening = false
                }
            }
            Reminders.reschedule()
        }
    }
}

/// Alternate app icons. Obsidian is the default; the others are a Ownworth Plus perk.
enum AppIcon: String, CaseIterable, Identifiable {
    case dusk, dawn, day, night
    var id: String { rawValue }
    var title: String {
        switch self {
        case .dusk: "Obsidian (default)"
        case .dawn: "Ivory"
        case .day: "Champagne"
        case .night: "Midnight"
        }
    }
    /// nil means the primary icon.
    var assetName: String? {
        switch self {
        case .dusk: nil
        case .dawn: "AppIconDawn"
        case .day: "AppIconDay"
        case .night: "AppIconNight"
        }
    }
    var isPlus: Bool { self != .dusk }
}
