import SwiftUI

// MARK: - Design Tokens

enum Design {
    
    // MARK: Colors
    enum Colors {
        /// #f0eee6 — Claude-inspired warm cream background
        static let background = Color(red: 240/255, green: 238/255, blue: 230/255)
        
        /// #d97757 — Hermès orange, for high-value assets & accents
        static let accent = Color(red: 217/255, green: 119/255, blue: 87/255)
        
        /// #526D59 — Sage green, for healthy CPH decrease
        static let positive = Color(red: 82/255, green: 109/255, blue: 89/255)
        
        /// Primary text — warm dark charcoal
        static let textPrimary = Color(red: 44/255, green: 42/255, blue: 40/255)
        
        /// Secondary text — muted
        static let textSecondary = Color(red: 138/255, green: 134/255, blue: 128/255)
        
        /// Tertiary text — very subtle
        static let textTertiary = Color(red: 180/255, green: 176/255, blue: 168/255)
        
        /// Card background — slightly lighter than page
        static let card = Color.white
        
        /// Card border — subtle warm gray
        static let cardBorder = Color(red: 220/255, green: 216/255, blue: 208/255)
        
        /// Warning — for inefficient spending
        static let warning = Color(red: 217/255, green: 119/255, blue: 87/255).opacity(0.8)
        
        /// Budget warning pulse — warm orange for breathing animation
        static let budgetWarningPulse = Color(red: 230/255, green: 160/255, blue: 50/255)
        
        /// Dot inactive
        static let dotInactive = Color(red: 220/255, green: 216/255, blue: 208/255)
        
        /// Elevated card — warm cream, slightly lighter than page background
        static let cardElevated = Color(red: 247/255, green: 244/255, blue: 236/255)
        
        /// Divider line — very subtle warm gray
        static let divider = Color(red: 220/255, green: 216/255, blue: 208/255).opacity(0.4)
        
        // MARK: Morandi Theme Palette
        /// Soft muted background tints for skill cards
        static let morandiPalette: [Color] = [
            Color(red: 192/255, green: 210/255, blue: 195/255), // 淡苔绿
            Color(red: 183/255, green: 200/255, blue: 216/255), // 雾蓝
            Color(red: 210/255, green: 190/255, blue: 180/255), // 暖杏
            Color(red: 200/255, green: 186/255, blue: 210/255), // 淡藤紫
            Color(red: 215/255, green: 200/255, blue: 182/255), // 奶茶
            Color(red: 188/255, green: 205/255, blue: 205/255), // 青瓷
            Color(red: 212/255, green: 195/255, blue: 195/255), // 烟粉
            Color(red: 195/255, green: 208/255, blue: 185/255), // 豆绿
        ]
        
        /// Deterministically pick a Morandi color based on skill title
        static func morandiColor(for title: String) -> Color {
            let hash = abs(title.hashValue)
            return morandiPalette[hash % morandiPalette.count]
        }
    }
    
    // MARK: Fonts
    enum Fonts {
        /// Monospaced large number display (Zen Number)
        static func zenNumber(size: CGFloat = 56) -> Font {
            .system(size: size, weight: .light, design: .monospaced)
        }
        
        /// Hero number — for the main CPH card (bold, prominent)
        static func heroNumber(size: CGFloat = 36) -> Font {
            .system(size: size, weight: .semibold, design: .monospaced)
        }
        
        /// Stat number — for secondary summary cards
        static func statNumber(size: CGFloat = 18) -> Font {
            .system(size: size, weight: .medium, design: .monospaced)
        }
        
        /// Monospaced medium for delta values
        static func delta(size: CGFloat = 24) -> Font {
            .system(size: size, weight: .medium, design: .monospaced)
        }
        
        /// Section labels
        static func label(size: CGFloat = 13) -> Font {
            .system(size: size, weight: .medium, design: .rounded)
        }
        
        /// Body text
        static func body(size: CGFloat = 15) -> Font {
            .system(size: size, weight: .regular, design: .rounded)
        }
        
        /// Card titles
        static func cardTitle(size: CGFloat = 17) -> Font {
            .system(size: size, weight: .semibold, design: .rounded)
        }
        
        /// Page headline — bold modern sans-serif
        static func headline(size: CGFloat = 20) -> Font {
            .system(size: size, weight: .bold, design: .rounded)
        }
    }
    
    // MARK: Spacing
    enum Spacing {
        static let xs: CGFloat = 4
        static let sm: CGFloat = 8
        static let md: CGFloat = 16
        static let lg: CGFloat = 24
        static let xl: CGFloat = 32
        static let xxl: CGFloat = 48
    }
    
    // MARK: Corner Radius
    enum Radius {
        static let sm: CGFloat = 8
        static let md: CGFloat = 12
        static let lg: CGFloat = 16
        static let xl: CGFloat = 20
    }
}

// MARK: - View Modifiers

struct BentoCardModifier: ViewModifier {
    var backgroundColor: Color = Design.Colors.card
    
    func body(content: Content) -> some View {
        content
            .padding(Design.Spacing.md)
            .background(backgroundColor)
            .clipShape(RoundedRectangle(cornerRadius: Design.Radius.md))
            .overlay(
                RoundedRectangle(cornerRadius: Design.Radius.md)
                    .stroke(Design.Colors.cardBorder.opacity(0.5), lineWidth: 0.5)
            )
            .shadow(color: .black.opacity(0.06), radius: 12, x: 0, y: 4)
    }
}

struct GlassCardModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(Design.Spacing.md)
            .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: Design.Radius.md))
            .shadow(color: .black.opacity(0.08), radius: 16, x: 0, y: 6)
    }
}

extension View {
    func bentoCard() -> some View {
        modifier(BentoCardModifier())
    }
    
    func bentoCard(background: Color) -> some View {
        modifier(BentoCardModifier(backgroundColor: background))
    }
    
    func glassCard() -> some View {
        modifier(GlassCardModifier())
    }
}
