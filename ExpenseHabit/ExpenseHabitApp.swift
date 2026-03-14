import SwiftUI
import SwiftData

/// Global locale helper — reads UserDefaults "appLanguage" so that
/// `String(localized:bundle:)` calls in model code respect the in-app language switch.
/// The `locale:` parameter only affects formatting; `bundle:` controls which language is used.
enum AppLocale {
    static var current: Locale {
        let lang = UserDefaults.standard.string(forKey: "appLanguage") ?? ""
        return lang.isEmpty ? .autoupdatingCurrent : Locale(identifier: lang)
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
        }
        .modelContainer(sharedModelContainer)
    }
}

struct MainTabView: View {
    init() {
        UITabBar.appearance().unselectedItemTintColor = UIColor(red: 0.4, green: 0.4, blue: 0.4, alpha: 1.0) // #666666 warm gray
    }
    
    var body: some View {
        TabView {
            NavigationStack {
                WidgetHomeView()
            }
            .tabItem {
                Label("首页", systemImage: "house.fill")
            }
            
            NavigationStack {
                SkillListView()
            }
            .tabItem {
                Label("技能", systemImage: "heart.fill")
            }
            
            NavigationStack {
                PortfolioView()
            }
            .tabItem {
                Label("组合", systemImage: "square.grid.2x2.fill")
            }
            
            NavigationStack {
                SettingsView()
            }
            .tabItem {
                Label("设置", systemImage: "gearshape.fill")
            }
        }
        .tint(Design.Colors.accent)
    }
}
