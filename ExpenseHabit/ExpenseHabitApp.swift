import SwiftUI
import SwiftData

@main
struct ExpenseHabitApp: App {
    var body: some Scene {
        WindowGroup {
            MainTabView()
        }
        .modelContainer(for: [Hobby.self, HardAsset.self, SoftAsset.self, BudgetSettings.self])
    }
}

struct MainTabView: View {
    var body: some View {
        TabView {
            NavigationStack {
                HobbyListView()
            }
            .tabItem {
                Label("爱好", systemImage: "heart.fill")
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
