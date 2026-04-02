import SwiftUI

// MARK: - Color Theme

/// Defines all semantic colors for a theme
struct ColorTheme: Identifiable {
    let id: String          // Unique key for AppStorage
    let localizedNameKey: String.LocalizationValue // Display name key
    let icon: String        // SF Symbol for preview
    
    // Core colors
    let background: Color
    let accent: Color
    let positive: Color
    let negative: Color
    let yellowWarning: Color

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

    // Orbit / decorative lines
    let orbitLine: Color

    // Morandi palette for skill cards
    let morandiPalette: [Color]
    
    /// Dynamic display name based on current in-app locale
    var name: String {
        String(localized: localizedNameKey, bundle: AppLocale.bundle)
    }
    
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
        localizedNameKey: "暖奶油",
        icon: "sun.max.fill",
        background: Color(red: 240/255, green: 238/255, blue: 230/255),
        accent: Color(red: 217/255, green: 119/255, blue: 87/255),
        positive: Color(red: 82/255, green: 109/255, blue: 89/255),
        negative: Color(red: 195/255, green: 70/255, blue: 60/255),
        yellowWarning: Color(red: 200/255, green: 155/255, blue: 50/255),
        textPrimary: Color(red: 44/255, green: 42/255, blue: 40/255),
        textSecondary: Color(red: 120/255, green: 112/255, blue: 100/255),
        textTertiary: Color(red: 165/255, green: 158/255, blue: 148/255),
        card: .white,
        cardBorder: Color(red: 220/255, green: 216/255, blue: 208/255),
        cardElevated: Color(red: 247/255, green: 244/255, blue: 236/255),
        divider: Color(red: 220/255, green: 216/255, blue: 208/255).opacity(0.4),
        dotInactive: Color(red: 220/255, green: 216/255, blue: 208/255),
        budgetWarningPulse: Color(red: 200/255, green: 155/255, blue: 50/255),
        orbitLine: Color(red: 44/255, green: 42/255, blue: 40/255),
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
    
    // MARK: — 暖色系
    
    /// 落日余晖 — 暖橘珊瑚，温暖明亮
    static let sunsetGlow = ColorTheme(
        id: "sunsetGlow",
        localizedNameKey: "落日余晖",
        icon: "sunset.fill",
        background: Color(red: 255/255, green: 243/255, blue: 230/255),
        accent: Color(red: 225/255, green: 95/255, blue: 65/255),
        positive: Color(red: 76/255, green: 145/255, blue: 95/255),
        negative: Color(red: 200/255, green: 65/255, blue: 55/255),
        yellowWarning: Color(red: 200/255, green: 155/255, blue: 50/255),
        textPrimary: Color(red: 58/255, green: 38/255, blue: 28/255),
        textSecondary: Color(red: 128/255, green: 98/255, blue: 78/255),
        textTertiary: Color(red: 168/255, green: 142/255, blue: 125/255),
        card: Color(red: 255/255, green: 250/255, blue: 244/255),
        cardBorder: Color(red: 238/255, green: 218/255, blue: 198/255),
        cardElevated: Color(red: 252/255, green: 245/255, blue: 236/255),
        divider: Color(red: 238/255, green: 218/255, blue: 198/255).opacity(0.4),
        dotInactive: Color(red: 238/255, green: 218/255, blue: 198/255),
        budgetWarningPulse: Color(red: 200/255, green: 155/255, blue: 50/255),
        orbitLine: Color(red: 58/255, green: 38/255, blue: 28/255),
        morandiPalette: [
            Color(red: 225/255, green: 190/255, blue: 170/255),
            Color(red: 210/255, green: 175/255, blue: 155/255),
            Color(red: 235/255, green: 200/255, blue: 175/255),
            Color(red: 200/255, green: 170/255, blue: 145/255),
            Color(red: 220/255, green: 185/255, blue: 160/255),
            Color(red: 240/255, green: 210/255, blue: 185/255),
            Color(red: 215/255, green: 180/255, blue: 160/255),
            Color(red: 230/255, green: 195/255, blue: 170/255),
        ]
    )
    
    /// 樱花物语 — 柔和粉色，浪漫温柔
    static let cherryBlossom = ColorTheme(
        id: "cherryBlossom",
        localizedNameKey: "樱花物语",
        icon: "camera.macro",
        background: Color(red: 252/255, green: 240/255, blue: 245/255),
        accent: Color(red: 210/255, green: 90/255, blue: 130/255),
        positive: Color(red: 90/255, green: 155/255, blue: 120/255),
        negative: Color(red: 195/255, green: 65/255, blue: 75/255),
        yellowWarning: Color(red: 200/255, green: 155/255, blue: 50/255),
        textPrimary: Color(red: 55/255, green: 35/255, blue: 42/255),
        textSecondary: Color(red: 120/255, green: 92/255, blue: 102/255),
        textTertiary: Color(red: 165/255, green: 142/255, blue: 150/255),
        card: Color(red: 255/255, green: 248/255, blue: 250/255),
        cardBorder: Color(red: 235/255, green: 210/255, blue: 220/255),
        cardElevated: Color(red: 253/255, green: 244/255, blue: 248/255),
        divider: Color(red: 235/255, green: 210/255, blue: 220/255).opacity(0.4),
        dotInactive: Color(red: 235/255, green: 210/255, blue: 220/255),
        budgetWarningPulse: Color(red: 200/255, green: 155/255, blue: 50/255),
        orbitLine: Color(red: 55/255, green: 35/255, blue: 42/255),
        morandiPalette: [
            Color(red: 230/255, green: 195/255, blue: 205/255),
            Color(red: 215/255, green: 185/255, blue: 200/255),
            Color(red: 240/255, green: 210/255, blue: 218/255),
            Color(red: 210/255, green: 190/255, blue: 210/255),
            Color(red: 225/255, green: 200/255, blue: 210/255),
            Color(red: 235/255, green: 205/255, blue: 215/255),
            Color(red: 220/255, green: 192/255, blue: 205/255),
            Color(red: 238/255, green: 215/255, blue: 222/255),
        ]
    )
    
    /// 秋日森林 — 琥珀棕金，大地暖色
    static let autumnForest = ColorTheme(
        id: "autumnForest",
        localizedNameKey: "秋日森林",
        icon: "leaf.fill",
        background: Color(red: 245/255, green: 238/255, blue: 225/255),
        accent: Color(red: 180/255, green: 110/255, blue: 45/255),
        positive: Color(red: 85/255, green: 130/255, blue: 75/255),
        negative: Color(red: 185/255, green: 65/255, blue: 50/255),
        yellowWarning: Color(red: 210/255, green: 145/255, blue: 40/255),
        textPrimary: Color(red: 50/255, green: 38/255, blue: 25/255),
        textSecondary: Color(red: 115/255, green: 95/255, blue: 72/255),
        textTertiary: Color(red: 162/255, green: 145/255, blue: 125/255),
        card: Color(red: 252/255, green: 248/255, blue: 240/255),
        cardBorder: Color(red: 225/255, green: 212/255, blue: 192/255),
        cardElevated: Color(red: 250/255, green: 244/255, blue: 234/255),
        divider: Color(red: 225/255, green: 212/255, blue: 192/255).opacity(0.4),
        dotInactive: Color(red: 225/255, green: 212/255, blue: 192/255),
        budgetWarningPulse: Color(red: 210/255, green: 145/255, blue: 40/255),
        orbitLine: Color(red: 50/255, green: 38/255, blue: 25/255),
        morandiPalette: [
            Color(red: 200/255, green: 180/255, blue: 155/255),
            Color(red: 185/255, green: 170/255, blue: 148/255),
            Color(red: 175/255, green: 195/255, blue: 165/255),
            Color(red: 210/255, green: 190/255, blue: 165/255),
            Color(red: 190/255, green: 175/255, blue: 155/255),
            Color(red: 195/255, green: 185/255, blue: 160/255),
            Color(red: 205/255, green: 185/255, blue: 170/255),
            Color(red: 180/255, green: 190/255, blue: 170/255),
        ]
    )
    
    // MARK: — 冷色系
    
    /// 海风轻拂 — 天际蓝，清新冷色亮调
    static let oceanBreeze = ColorTheme(
        id: "oceanBreeze",
        localizedNameKey: "海风轻拂",
        icon: "water.waves",
        background: Color(red: 230/255, green: 242/255, blue: 252/255),
        accent: Color(red: 30/255, green: 120/255, blue: 200/255),
        positive: Color(red: 56/255, green: 142/255, blue: 60/255),
        negative: Color(red: 195/255, green: 60/255, blue: 55/255),
        yellowWarning: Color(red: 200/255, green: 155/255, blue: 50/255),
        textPrimary: Color(red: 22/255, green: 38/255, blue: 55/255),
        textSecondary: Color(red: 82/255, green: 105/255, blue: 128/255),
        textTertiary: Color(red: 135/255, green: 155/255, blue: 175/255),
        card: .white,
        cardBorder: Color(red: 198/255, green: 220/255, blue: 240/255),
        cardElevated: Color(red: 240/255, green: 248/255, blue: 255/255),
        divider: Color(red: 198/255, green: 220/255, blue: 240/255).opacity(0.4),
        dotInactive: Color(red: 198/255, green: 220/255, blue: 240/255),
        budgetWarningPulse: Color(red: 200/255, green: 155/255, blue: 50/255),
        orbitLine: Color(red: 22/255, green: 38/255, blue: 55/255),
        morandiPalette: [
            Color(red: 155/255, green: 200/255, blue: 235/255),
            Color(red: 140/255, green: 195/255, blue: 230/255),
            Color(red: 170/255, green: 210/255, blue: 240/255),
            Color(red: 150/255, green: 190/255, blue: 225/255),
            Color(red: 165/255, green: 205/255, blue: 235/255),
            Color(red: 180/255, green: 215/255, blue: 242/255),
            Color(red: 145/255, green: 195/255, blue: 228/255),
            Color(red: 175/255, green: 208/255, blue: 238/255),
        ]
    )
    
    /// 薰衣草梦 — 柔紫淡雅，冷色柔调
    static let lavenderDream = ColorTheme(
        id: "lavenderDream",
        localizedNameKey: "薰衣草梦",
        icon: "sparkles",
        background: Color(red: 245/255, green: 240/255, blue: 252/255),
        accent: Color(red: 130/255, green: 90/255, blue: 200/255),
        positive: Color(red: 70/255, green: 150/255, blue: 105/255),
        negative: Color(red: 190/255, green: 60/255, blue: 70/255),
        yellowWarning: Color(red: 200/255, green: 155/255, blue: 50/255),
        textPrimary: Color(red: 38/255, green: 30/255, blue: 55/255),
        textSecondary: Color(red: 95/255, green: 85/255, blue: 120/255),
        textTertiary: Color(red: 148/255, green: 140/255, blue: 168/255),
        card: Color(red: 252/255, green: 249/255, blue: 255/255),
        cardBorder: Color(red: 220/255, green: 210/255, blue: 238/255),
        cardElevated: Color(red: 248/255, green: 244/255, blue: 254/255),
        divider: Color(red: 220/255, green: 210/255, blue: 238/255).opacity(0.4),
        dotInactive: Color(red: 220/255, green: 210/255, blue: 238/255),
        budgetWarningPulse: Color(red: 200/255, green: 155/255, blue: 50/255),
        orbitLine: Color(red: 38/255, green: 30/255, blue: 55/255),
        morandiPalette: [
            Color(red: 200/255, green: 186/255, blue: 225/255),
            Color(red: 190/255, green: 180/255, blue: 215/255),
            Color(red: 210/255, green: 195/255, blue: 230/255),
            Color(red: 185/255, green: 175/255, blue: 210/255),
            Color(red: 205/255, green: 190/255, blue: 222/255),
            Color(red: 215/255, green: 200/255, blue: 232/255),
            Color(red: 195/255, green: 185/255, blue: 218/255),
            Color(red: 208/255, green: 195/255, blue: 228/255),
        ]
    )
    
    /// 极光冰原 — 冷色深调，极地感
    static let arcticAurora = ColorTheme(
        id: "arcticAurora",
        localizedNameKey: "极光冰原",
        icon: "snowflake",
        background: Color(red: 18/255, green: 30/255, blue: 38/255),
        accent: Color(red: 50/255, green: 210/255, blue: 170/255),
        positive: Color(red: 80/255, green: 200/255, blue: 130/255),
        negative: Color(red: 220/255, green: 80/255, blue: 75/255),
        yellowWarning: Color(red: 230/255, green: 175/255, blue: 60/255),
        textPrimary: Color(red: 220/255, green: 235/255, blue: 240/255),
        textSecondary: Color(red: 140/255, green: 170/255, blue: 185/255),
        textTertiary: Color(red: 95/255, green: 120/255, blue: 135/255),
        card: Color(red: 28/255, green: 45/255, blue: 55/255),
        cardBorder: Color(red: 50/255, green: 72/255, blue: 85/255),
        cardElevated: Color(red: 35/255, green: 52/255, blue: 65/255),
        divider: Color(red: 50/255, green: 72/255, blue: 85/255).opacity(0.4),
        dotInactive: Color(red: 50/255, green: 72/255, blue: 85/255),
        budgetWarningPulse: Color(red: 230/255, green: 175/255, blue: 60/255),
        orbitLine: Color(red: 220/255, green: 235/255, blue: 240/255),
        morandiPalette: [
            Color(red: 55/255, green: 95/255, blue: 100/255),
            Color(red: 50/255, green: 85/255, blue: 95/255),
            Color(red: 60/255, green: 100/255, blue: 90/255),
            Color(red: 48/255, green: 80/255, blue: 105/255),
            Color(red: 58/255, green: 92/255, blue: 95/255),
            Color(red: 52/255, green: 88/255, blue: 85/255),
            Color(red: 62/255, green: 98/255, blue: 105/255),
            Color(red: 55/255, green: 90/255, blue: 92/255),
        ]
    )

    // MARK: — 暗色系

    /// 午夜金辉 — 深色暖调，奢华金色
    static let midnightGold = ColorTheme(
        id: "midnightGold",
        localizedNameKey: "午夜金辉",
        icon: "moon.stars.fill",
        background: Color(red: 22/255, green: 20/255, blue: 28/255),
        accent: Color(red: 218/255, green: 175/255, blue: 85/255),
        positive: Color(red: 115/255, green: 185/255, blue: 120/255),
        negative: Color(red: 210/255, green: 75/255, blue: 65/255),
        yellowWarning: Color(red: 218/255, green: 175/255, blue: 85/255),
        textPrimary: Color(red: 238/255, green: 232/255, blue: 220/255),
        textSecondary: Color(red: 165/255, green: 155/255, blue: 140/255),
        textTertiary: Color(red: 115/255, green: 108/255, blue: 98/255),
        card: Color(red: 32/255, green: 30/255, blue: 42/255),
        cardBorder: Color(red: 58/255, green: 54/255, blue: 68/255),
        cardElevated: Color(red: 40/255, green: 38/255, blue: 52/255),
        divider: Color(red: 58/255, green: 54/255, blue: 68/255).opacity(0.4),
        dotInactive: Color(red: 58/255, green: 54/255, blue: 68/255),
        budgetWarningPulse: Color(red: 218/255, green: 175/255, blue: 85/255),
        orbitLine: Color(red: 238/255, green: 232/255, blue: 220/255),
        morandiPalette: [
            Color(red: 95/255, green: 82/255, blue: 60/255),
            Color(red: 85/255, green: 75/255, blue: 55/255),
            Color(red: 75/255, green: 88/255, blue: 70/255),
            Color(red: 100/255, green: 85/255, blue: 65/255),
            Color(red: 80/255, green: 78/255, blue: 65/255),
            Color(red: 90/255, green: 80/255, blue: 68/255),
            Color(red: 88/255, green: 82/255, blue: 72/255),
            Color(red: 78/255, green: 85/255, blue: 75/255),
        ]
    )

    /// 深空黑 — 暗色冷调，极客科技风
    static let deepSpace = ColorTheme(
        id: "deepSpace",
        localizedNameKey: "深空黑",
        icon: "allergens.fill",
        background: Color(red: 12/255, green: 12/255, blue: 20/255),
        accent: Color(red: 80/255, green: 140/255, blue: 255/255),
        positive: Color(red: 60/255, green: 200/255, blue: 150/255),
        negative: Color(red: 230/255, green: 80/255, blue: 70/255),
        yellowWarning: Color(red: 255/255, green: 180/255, blue: 50/255),
        textPrimary: Color(red: 230/255, green: 232/255, blue: 240/255),
        textSecondary: Color(red: 135/255, green: 140/255, blue: 160/255),
        textTertiary: Color(red: 85/255, green: 90/255, blue: 110/255),
        card: Color(red: 22/255, green: 22/255, blue: 35/255),
        cardBorder: Color(red: 45/255, green: 45/255, blue: 65/255),
        cardElevated: Color(red: 28/255, green: 28/255, blue: 42/255),
        divider: Color(red: 45/255, green: 45/255, blue: 65/255).opacity(0.4),
        dotInactive: Color(red: 45/255, green: 45/255, blue: 65/255),
        budgetWarningPulse: Color(red: 255/255, green: 180/255, blue: 50/255),
        orbitLine: Color(red: 230/255, green: 232/255, blue: 240/255),
        morandiPalette: [
            Color(red: 50/255, green: 60/255, blue: 95/255),
            Color(red: 45/255, green: 55/255, blue: 85/255),
            Color(red: 55/255, green: 65/255, blue: 100/255),
            Color(red: 48/255, green: 58/255, blue: 90/255),
            Color(red: 52/255, green: 62/255, blue: 92/255),
            Color(red: 58/255, green: 68/255, blue: 98/255),
            Color(red: 42/255, green: 52/255, blue: 82/255),
            Color(red: 55/255, green: 60/255, blue: 88/255),
        ]
    )

    // MARK: — 极亮中性

    /// 极简白 — 纯白极简，石墨点缀
    static let pureLight = ColorTheme(
        id: "pureLight",
        localizedNameKey: "极简白",
        icon: "sun.min.fill",
        background: Color(red: 248/255, green: 248/255, blue: 250/255),
        accent: Color(red: 55/255, green: 55/255, blue: 65/255),
        positive: Color(red: 46/255, green: 140/255, blue: 80/255),
        negative: Color(red: 195/255, green: 60/255, blue: 55/255),
        yellowWarning: Color(red: 200/255, green: 155/255, blue: 50/255),
        textPrimary: Color(red: 25/255, green: 25/255, blue: 30/255),
        textSecondary: Color(red: 105/255, green: 105/255, blue: 115/255),
        textTertiary: Color(red: 158/255, green: 158/255, blue: 168/255),
        card: .white,
        cardBorder: Color(red: 228/255, green: 228/255, blue: 232/255),
        cardElevated: Color(red: 245/255, green: 245/255, blue: 248/255),
        divider: Color(red: 228/255, green: 228/255, blue: 232/255).opacity(0.4),
        dotInactive: Color(red: 228/255, green: 228/255, blue: 232/255),
        budgetWarningPulse: Color(red: 200/255, green: 155/255, blue: 50/255),
        orbitLine: Color(red: 25/255, green: 25/255, blue: 30/255),
        morandiPalette: [
            Color(red: 195/255, green: 195/255, blue: 205/255),
            Color(red: 205/255, green: 205/255, blue: 212/255),
            Color(red: 185/255, green: 195/255, blue: 200/255),
            Color(red: 200/255, green: 200/255, blue: 208/255),
            Color(red: 190/255, green: 198/255, blue: 205/255),
            Color(red: 210/255, green: 208/255, blue: 215/255),
            Color(red: 198/255, green: 200/255, blue: 210/255),
            Color(red: 188/255, green: 192/255, blue: 202/255),
        ]
    )
    
    /// All available themes in display order
    static let allThemes: [ColorTheme] = [
        .warmCream, .sunsetGlow, .cherryBlossom, .autumnForest,
        .oceanBreeze, .lavenderDream, .arcticAurora,
        .midnightGold, .deepSpace, .pureLight,
    ]
}

// MARK: - Theme Manager

@Observable
final class ThemeManager {
    static let shared = ThemeManager()
    
    /// 当前版本固定主题：暖奶油
    var current: ColorTheme {
        .warmCream
    }
    
    private init() {}
}
