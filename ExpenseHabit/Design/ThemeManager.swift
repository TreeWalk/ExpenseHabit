import SwiftUI

// MARK: - Color Theme

/// Defines all semantic colors for a theme
struct ColorTheme: Identifiable {
    let id: String          // Unique key for AppStorage
    let name: String        // Display name (中文)
    let icon: String        // SF Symbol for preview
    
    // Core colors
    let background: Color
    let accent: Color
    let positive: Color
    
    // Text colors
    let textPrimary: Color
    let textSecondary: Color
    let textTertiary: Color
    
    // Card colors
    let card: Color
    let cardBorder: Color
    let cardElevated: Color
    
    // Utility colors
    let divider: Color
    let dotInactive: Color
    let budgetWarningPulse: Color
    
    // Morandi palette for skill cards
    let morandiPalette: [Color]
    
    /// Warning color derived from accent
    var warning: Color { accent.opacity(0.8) }
    
    /// Deterministically pick a Morandi color based on skill title
    func morandiColor(for title: String) -> Color {
        let hash = abs(title.hashValue)
        return morandiPalette[hash % morandiPalette.count]
    }
}

// MARK: - Preset Themes

extension ColorTheme {
    
    /// 暖奶油 — 当前默认主题 (Claude-inspired warm cream)
    static let warmCream = ColorTheme(
        id: "warmCream",
        name: "暖奶油",
        icon: "sun.max.fill",
        background: Color(red: 240/255, green: 238/255, blue: 230/255),
        accent: Color(red: 217/255, green: 119/255, blue: 87/255),
        positive: Color(red: 82/255, green: 109/255, blue: 89/255),
        textPrimary: Color(red: 44/255, green: 42/255, blue: 40/255),
        textSecondary: Color(red: 138/255, green: 134/255, blue: 128/255),
        textTertiary: Color(red: 180/255, green: 176/255, blue: 168/255),
        card: .white,
        cardBorder: Color(red: 220/255, green: 216/255, blue: 208/255),
        cardElevated: Color(red: 247/255, green: 244/255, blue: 236/255),
        divider: Color(red: 220/255, green: 216/255, blue: 208/255).opacity(0.4),
        dotInactive: Color(red: 220/255, green: 216/255, blue: 208/255),
        budgetWarningPulse: Color(red: 230/255, green: 160/255, blue: 50/255),
        morandiPalette: [
            Color(red: 192/255, green: 210/255, blue: 195/255),
            Color(red: 183/255, green: 200/255, blue: 216/255),
            Color(red: 210/255, green: 190/255, blue: 180/255),
            Color(red: 200/255, green: 186/255, blue: 210/255),
            Color(red: 215/255, green: 200/255, blue: 182/255),
            Color(red: 188/255, green: 205/255, blue: 205/255),
            Color(red: 212/255, green: 195/255, blue: 195/255),
            Color(red: 195/255, green: 208/255, blue: 185/255),
        ]
    )
    
    /// 薄荷清新 — Fresh mint green
    static let mint = ColorTheme(
        id: "mint",
        name: "薄荷清新",
        icon: "leaf.fill",
        background: Color(red: 232/255, green: 245/255, blue: 233/255),
        accent: Color(red: 46/255, green: 125/255, blue: 91/255),
        positive: Color(red: 56/255, green: 142/255, blue: 60/255),
        textPrimary: Color(red: 33/255, green: 43/255, blue: 35/255),
        textSecondary: Color(red: 105/255, green: 126/255, blue: 110/255),
        textTertiary: Color(red: 158/255, green: 176/255, blue: 162/255),
        card: .white,
        cardBorder: Color(red: 200/255, green: 224/255, blue: 204/255),
        cardElevated: Color(red: 241/255, green: 250/255, blue: 242/255),
        divider: Color(red: 200/255, green: 224/255, blue: 204/255).opacity(0.4),
        dotInactive: Color(red: 200/255, green: 224/255, blue: 204/255),
        budgetWarningPulse: Color(red: 230/255, green: 160/255, blue: 50/255),
        morandiPalette: [
            Color(red: 165/255, green: 214/255, blue: 167/255),
            Color(red: 178/255, green: 223/255, blue: 219/255),
            Color(red: 200/255, green: 230/255, blue: 201/255),
            Color(red: 185/255, green: 206/255, blue: 172/255),
            Color(red: 174/255, green: 213/255, blue: 195/255),
            Color(red: 199/255, green: 226/255, blue: 213/255),
            Color(red: 188/255, green: 220/255, blue: 190/255),
            Color(red: 206/255, green: 230/255, blue: 210/255),
        ]
    )
    
    /// 海洋蓝 — Ocean blue, calm & cool
    static let ocean = ColorTheme(
        id: "ocean",
        name: "海洋蓝",
        icon: "water.waves",
        background: Color(red: 227/255, green: 240/255, blue: 250/255),
        accent: Color(red: 41/255, green: 118/255, blue: 184/255),
        positive: Color(red: 56/255, green: 142/255, blue: 60/255),
        textPrimary: Color(red: 26/255, green: 42/255, blue: 58/255),
        textSecondary: Color(red: 100/255, green: 120/255, blue: 140/255),
        textTertiary: Color(red: 150/255, green: 170/255, blue: 188/255),
        card: .white,
        cardBorder: Color(red: 195/255, green: 218/255, blue: 238/255),
        cardElevated: Color(red: 238/255, green: 246/255, blue: 252/255),
        divider: Color(red: 195/255, green: 218/255, blue: 238/255).opacity(0.4),
        dotInactive: Color(red: 195/255, green: 218/255, blue: 238/255),
        budgetWarningPulse: Color(red: 230/255, green: 160/255, blue: 50/255),
        morandiPalette: [
            Color(red: 144/255, green: 202/255, blue: 249/255),
            Color(red: 129/255, green: 212/255, blue: 250/255),
            Color(red: 179/255, green: 229/255, blue: 252/255),
            Color(red: 159/255, green: 196/255, blue: 230/255),
            Color(red: 171/255, green: 205/255, blue: 239/255),
            Color(red: 187/255, green: 222/255, blue: 251/255),
            Color(red: 165/255, green: 210/255, blue: 235/255),
            Color(red: 155/255, green: 195/255, blue: 228/255),
        ]
    )
    
    /// 暗夜模式 — Dark mode with warm accent
    static let darkNight = ColorTheme(
        id: "darkNight",
        name: "暗夜模式",
        icon: "moon.stars.fill",
        background: Color(red: 26/255, green: 26/255, blue: 46/255),
        accent: Color(red: 224/255, green: 122/255, blue: 95/255),
        positive: Color(red: 118/255, green: 185/255, blue: 128/255),
        textPrimary: Color(red: 230/255, green: 228/255, blue: 240/255),
        textSecondary: Color(red: 156/255, green: 154/255, blue: 175/255),
        textTertiary: Color(red: 110/255, green: 108/255, blue: 130/255),
        card: Color(red: 36/255, green: 36/255, blue: 66/255),
        cardBorder: Color(red: 60/255, green: 58/255, blue: 90/255),
        cardElevated: Color(red: 42/255, green: 42/255, blue: 72/255),
        divider: Color(red: 60/255, green: 58/255, blue: 90/255).opacity(0.4),
        dotInactive: Color(red: 60/255, green: 58/255, blue: 90/255),
        budgetWarningPulse: Color(red: 230/255, green: 160/255, blue: 50/255),
        morandiPalette: [
            Color(red: 72/255, green: 100/255, blue: 85/255),
            Color(red: 68/255, green: 90/255, blue: 110/255),
            Color(red: 100/255, green: 80/255, blue: 75/255),
            Color(red: 88/255, green: 76/255, blue: 100/255),
            Color(red: 95/255, green: 85/255, blue: 72/255),
            Color(red: 70/255, green: 95/255, blue: 95/255),
            Color(red: 98/255, green: 82/255, blue: 82/255),
            Color(red: 78/255, green: 96/255, blue: 72/255),
        ]
    )
    
    /// 莫兰迪粉 — Soft Morandi pink
    static let morandiPink = ColorTheme(
        id: "morandiPink",
        name: "莫兰迪粉",
        icon: "heart.fill",
        background: Color(red: 245/255, green: 237/255, blue: 228/255),
        accent: Color(red: 193/255, green: 124/255, blue: 116/255),
        positive: Color(red: 120/255, green: 149/255, blue: 120/255),
        textPrimary: Color(red: 62/255, green: 50/255, blue: 48/255),
        textSecondary: Color(red: 145/255, green: 128/255, blue: 122/255),
        textTertiary: Color(red: 185/255, green: 172/255, blue: 166/255),
        card: Color(red: 250/255, green: 246/255, blue: 242/255),
        cardBorder: Color(red: 225/255, green: 212/255, blue: 205/255),
        cardElevated: Color(red: 248/255, green: 242/255, blue: 236/255),
        divider: Color(red: 225/255, green: 212/255, blue: 205/255).opacity(0.4),
        dotInactive: Color(red: 225/255, green: 212/255, blue: 205/255),
        budgetWarningPulse: Color(red: 230/255, green: 160/255, blue: 50/255),
        morandiPalette: [
            Color(red: 210/255, green: 185/255, blue: 180/255),
            Color(red: 195/255, green: 178/255, blue: 192/255),
            Color(red: 220/255, green: 195/255, blue: 188/255),
            Color(red: 205/255, green: 190/255, blue: 200/255),
            Color(red: 215/255, green: 200/255, blue: 192/255),
            Color(red: 200/255, green: 188/255, blue: 195/255),
            Color(red: 225/255, green: 205/255, blue: 198/255),
            Color(red: 195/255, green: 182/255, blue: 188/255),
        ]
    )
    
    /// All available themes in display order
    static let allThemes: [ColorTheme] = [
        .warmCream, .mint, .ocean, .darkNight, .morandiPink
    ]
}

// MARK: - Theme Manager

@Observable
final class ThemeManager {
    static let shared = ThemeManager()
    
    /// The selected theme key, persisted via UserDefaults
    var selectedThemeId: String {
        didSet {
            UserDefaults.standard.set(selectedThemeId, forKey: "selectedTheme")
        }
    }
    
    /// The currently active theme
    var current: ColorTheme {
        ColorTheme.allThemes.first(where: { $0.id == selectedThemeId }) ?? .warmCream
    }
    
    private init() {
        self.selectedThemeId = UserDefaults.standard.string(forKey: "selectedTheme") ?? "warmCream"
    }
    
    /// Switch to a new theme
    func setTheme(_ theme: ColorTheme) {
        selectedThemeId = theme.id
    }
}
