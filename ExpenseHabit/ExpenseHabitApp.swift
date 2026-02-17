import SwiftUI
import SwiftData

@main
struct ExpenseHabitApp: App {
    var body: some Scene {
        WindowGroup {
            MainTabView()
        }
        .modelContainer(for: [Hobby.self, HardAsset.self, SoftAsset.self, BudgetSettings.self, WidgetConfig.self])
    }
}

struct MainTabView: View {
    var body: some View {
        TabView {
            NavigationStack {
                WidgetHomeView()
            }
            .tabItem {
                Label("首页", systemImage: "house.fill")
            }
            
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
        .tint(Color(red: 190/255, green: 95/255, blue: 65/255))
    }
}
