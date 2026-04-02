import SwiftUI
import SwiftData
import Combine

/// Global locale helper — reads UserDefaults "appLanguage" so that
/// `String(localized:bundle:)` calls in model code respect the in-app language switch.
/// The `locale:` parameter only affects formatting; `bundle:` controls which language is used.
enum AppLocale {
    static var current: Locale {
        let lang = UserDefaults.standard.string(forKey: "appLanguage") ?? ""
        return lang.isEmpty ? .autoupdatingCurrent : Locale(identifier: lang)
    }

    static var usesEnglish: Bool {
        let lang = UserDefaults.standard.string(forKey: "appLanguage") ?? ""
        if !lang.isEmpty {
            return lang.hasPrefix("en")
        }
        return Locale.autoupdatingCurrent.identifier.hasPrefix("en")
    }

    static func text(zhHans: String, en: String) -> String {
        usesEnglish ? en : zhHans
    }
    
    /// Returns the .lproj bundle for the user-selected language, or .main if following system.
    static var bundle: Bundle {
        let lang = UserDefaults.standard.string(forKey: "appLanguage") ?? ""
        if lang.isEmpty { return .main }
        guard let path = Bundle.main.path(forResource: lang, ofType: "lproj"),
              let bundle = Bundle(path: path) else {
            return .main
        }
        return bundle
    }
}

@main
struct ExpenseHabitApp: App {
    @AppStorage("appLanguage") private var appLanguage: String = ""
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @Environment(\.scenePhase) private var scenePhase
    @State private var didRunLaunchRecovery = false
    private let checkpointTicker = Timer.publish(every: 30, on: .main, in: .common).autoconnect()
    
    private let sharedModelContainer: ModelContainer = {
        do {
            return try ModelContainer(
                for: Hobby.self,
                HardAsset.self,
                SoftAsset.self,
                EnjoymentLog.self,
                BudgetSettings.self,
                WidgetConfig.self,
                migrationPlan: ExpenseHabitMigrationPlan.self
            )
        } catch {
            fatalError("Failed to create SwiftData container: \(error)")
        }
    }()
    
    var body: some Scene {
        WindowGroup {
            Group {
                if hasCompletedOnboarding {
                    MainTabView()
                } else {
                    OnboardingView()
                }
            }
            .environment(\.locale, appLanguage.isEmpty ? .autoupdatingCurrent : Locale(identifier: appLanguage))
            .onAppear {
                if !didRunLaunchRecovery {
                    didRunLaunchRecovery = true
                    SessionRecoveryManager.recoverUnexpectedSessions(in: sharedModelContainer.mainContext)
                }
                
                // Clean up any stale Live Activities from previous app sessions
                LiveActivityManager.shared.cleanupStaleActivities()
                
                // ── 冷启动预热 ──
                // 1) 后台预解析所有 Lottie JSON，消除首次进入详情页的卡顿
                #if canImport(Lottie)
                LottieAnimationCache.preheatAll()
                #endif
                // 2) 仅预热触感引擎，避免任何可见 UI 副作用（如键盘闪现）
                HapticManager.warmUp()
            }
            .onChange(of: scenePhase) { _, newPhase in
                guard newPhase == .inactive || newPhase == .background else { return }
                SessionRecoveryManager.checkpointActiveSessions(in: sharedModelContainer.mainContext)
                try? sharedModelContainer.mainContext.save()
            }
            .onReceive(checkpointTicker) { _ in
                guard scenePhase == .active else { return }
                SessionRecoveryManager.checkpointActiveSessions(in: sharedModelContainer.mainContext)
            }
        }
        .modelContainer(sharedModelContainer)
    }
}

struct MainTabView: View {
    @State private var showRecoveryAlert = false
    @State private var recoveryAlertMessage = ""
    @State private var didLoadRecoveryAlert = false
    
    init() {
        UITabBar.appearance().unselectedItemTintColor = UIColor(red: 0.14, green: 0.14, blue: 0.16, alpha: 1.0)
    }
    
    var body: some View {
        TabView {
            NavigationStack {
                WidgetHomeView()
            }
            .tabItem {
                Label(AppLocale.text(zhHans: "首页", en: "Home"), systemImage: "house.fill")
            }
            
            NavigationStack {
                SkillListView()
            }
            .tabItem {
                Label(AppLocale.text(zhHans: "技能", en: "Skills"), systemImage: "brain.fill")
            }
            
            NavigationStack {
                PortfolioView()
            }
            .tabItem {
                Label(AppLocale.text(zhHans: "统计", en: "Stats"), systemImage: "chart.bar.fill")
            }
            
            NavigationStack {
                SettingsView()
            }
            .tabItem {
                Label(AppLocale.text(zhHans: "个人", en: "Profile"), systemImage: "sharedwithyou")
            }
        }
        .tint(Design.Colors.accent)
        .onAppear {
            guard !didLoadRecoveryAlert else { return }
            didLoadRecoveryAlert = true
            if let message = SessionRecoveryManager.consumePendingRecoveryMessage() {
                recoveryAlertMessage = message
                showRecoveryAlert = true
            }
        }
        .alert(AppLocale.text(zhHans: "计时已自动结束并保存", en: "Session ended and saved automatically"), isPresented: $showRecoveryAlert) {
            Button(AppLocale.text(zhHans: "知道了", en: "OK"), role: .cancel) {}
        } message: {
            Text(recoveryAlertMessage)
        }
    }
}

enum SessionRecoveryManager {
    private static let checkpointPrefix = "expenseHabit.session.checkpoint."
    private static let pendingRecoveryCountKey = "expenseHabit.session.pendingRecoveryCount"
    
    private static func defaultsKey(for hobby: Hobby) -> String {
        checkpointPrefix + String(describing: hobby.persistentModelID)
    }
    
    static func saveCheckpoint(for hobby: Hobby, at date: Date = Date()) {
        guard hobby.isSessionActive else { return }
        let timestamp = date.timeIntervalSince1970
        UserDefaults.standard.set(timestamp, forKey: defaultsKey(for: hobby))
    }
    
    static func clearCheckpoint(for hobby: Hobby) {
        UserDefaults.standard.removeObject(forKey: defaultsKey(for: hobby))
    }
    
    static func checkpointDate(for hobby: Hobby) -> Date? {
        let key = defaultsKey(for: hobby)
        guard let timestamp = UserDefaults.standard.object(forKey: key) as? TimeInterval else {
            return nil
        }
        guard timestamp.isFinite else { return nil }
        return Date(timeIntervalSince1970: timestamp)
    }
    
    @MainActor
    static func checkpointActiveSessions(in context: ModelContext, at date: Date = Date()) {
        let descriptor = FetchDescriptor<Hobby>(predicate: #Predicate { $0.isSessionActive })
        guard let hobbies = try? context.fetch(descriptor) else { return }
        for hobby in hobbies where !hobby.isPaused {
            saveCheckpoint(for: hobby, at: date)
        }
    }
    
    @MainActor
    static func recoverUnexpectedSessions(in context: ModelContext) {
        let descriptor = FetchDescriptor<Hobby>(predicate: #Predicate { $0.isSessionActive })
        guard let hobbies = try? context.fetch(descriptor), !hobbies.isEmpty else { return }
        
        var recoveredCount = 0
        for hobby in hobbies {
            if hobby.endSessionDueToUnexpectedExit() {
                recoveredCount += 1
            }
        }
        
        guard recoveredCount > 0 else { return }
        try? context.save()
        UserDefaults.standard.set(recoveredCount, forKey: pendingRecoveryCountKey)
    }
    
    static func consumePendingRecoveryMessage() -> String? {
        let defaults = UserDefaults.standard
        let recoveredCount = defaults.integer(forKey: pendingRecoveryCountKey)
        guard recoveredCount > 0 else { return nil }
        defaults.removeObject(forKey: pendingRecoveryCountKey)
        if recoveredCount == 1 {
            return AppLocale.text(
                zhHans: "上次有 1 条进行中的计时因异常退出被自动结束，并已保存到时间记录。",
                en: "1 active session was ended automatically after the app exited unexpectedly, and it has been saved to Time Records."
            )
        }
        return AppLocale.text(
            zhHans: "上次有 \(recoveredCount) 条进行中的计时因异常退出被自动结束，并已保存到时间记录。",
            en: "\(recoveredCount) active sessions were ended automatically after the app exited unexpectedly, and they have been saved to Time Records."
        )
    }
}
