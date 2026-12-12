import SwiftUI
import SwiftData

@main
struct RiseApp: App {
    @State private var store = Store()
    @State private var lock = AppLock()

    private let container: ModelContainer = {
        do {
            return try ModelContainer(for: CheckIn.self, Reframe.self, VaultItem.self, JourneyStep.self, PracticeLog.self, SelfWorthCheck.self)
        } catch {
            fatalError("Could not open the Ownworth journal: \(error)")
        }
    }()

    init() {
        PhoneSync.shared.activate(container: container)
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(store)
                .environment(lock)
                .task { await store.start() }
                .onOpenURL { Router.shared.handle($0) }
        }
        .modelContainer(container)
    }
}

struct RootView: View {
    @Environment(AppLock.self) private var lock
    @Environment(Store.self) private var store
    @State private var showWelcome = true
    @Environment(\.scenePhase) private var scenePhase
    @AppStorage("onboarded") private var onboarded = false
    @AppStorage("introPaywallShown") private var introPaywallShown = false
    @State private var showIntroPaywall = false

    var body: some View {
        ZStack {
            if onboarded {
                MainTabs()
                    .transition(.opacity)
            } else {
                OnboardingView {
                    withAnimation(.easeInOut(duration: 0.6)) { onboarded = true }
                    if !introPaywallShown {
                        introPaywallShown = true
                        Task {
                            try? await Task.sleep(for: .seconds(0.8))
                            showIntroPaywall = true
                        }
                    }
                }
                .transition(.opacity)
            }

            if lock.isLocked {
                LockView().transition(.opacity)
            }

            if showWelcome {
                WelcomeQuoteView(mode: store.hasPlus ? .member : .welcome) {
                    withAnimation(.easeInOut(duration: 0.7)) { showWelcome = false }
                }
                .transition(.opacity)
                .zIndex(10)
            } else if store.justPurchased {
                WelcomeQuoteView(mode: .purchased) {
                    withAnimation(.easeInOut(duration: 0.7)) { store.justPurchased = false }
                }
                .transition(.opacity)
                .zIndex(10)
            }
        }
        .overlay(alignment: .top) {
            if onboarded && !lock.isLocked && !showWelcome && !store.justPurchased { EncouragementBanner() }
        }
        .tint(Theme.coral)
        .animation(.easeOut(duration: 0.25), value: lock.isLocked)
        .sheet(isPresented: $showIntroPaywall) { PaywallView() }
        .task { IntroMusic.shared.playOnLaunch() }
        .onChange(of: scenePhase) { _, phase in
            switch phase {
            case .background:
                lock.relock()
                IntroMusic.shared.stop()
            case .active:
                if lock.isLocked { lock.authenticate() }
                if onboarded { Encourager.shared.appOpened() }
            default: break
            }
        }
    }
}

struct MainTabs: View {
    var body: some View {
        @Bindable var router = Router.shared
        TabView {
            Tab("Today", systemImage: "sun.horizon") { TodayView() }
            Tab("Journeys", systemImage: "map") { JourneysView() }
            Tab("Tools", systemImage: "sparkles") { ToolsView() }
            Tab("Insights", systemImage: "chart.line.uptrend.xyaxis") { InsightsView() }
        }
        .sheet(item: $router.sheet) { RouterSheet(destination: $0) }
    }
}

struct LockView: View {
    @Environment(AppLock.self) private var lock

    var body: some View {
        ZStack {
            SkyView(date: .now).ignoresSafeArea()
            Color.black.opacity(0.25).ignoresSafeArea()
            VStack(spacing: 18) {
                Spacer()
                Text("Ownworth").font(.serif(.largeTitle)).foregroundStyle(.white)
                Text("Your journal is locked.").foregroundStyle(.white.opacity(0.8))
                Button {
                    lock.authenticate()
                } label: {
                    Label("Unlock with \(lock.biometryName)", systemImage: "lock.open")
                }
                .buttonStyle(PrimaryButtonStyle(color: Theme.coral, textColor: Color(hex: 0x1A0F0B)))
                .padding(.horizontal, 40)
                Spacer().frame(height: 120)
            }
        }
        .onAppear { lock.authenticate() }
    }
}
