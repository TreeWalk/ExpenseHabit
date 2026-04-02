import SwiftUI

// MARK: - Design Tokens

enum Design {
    
    // MARK: Colors — Dynamic (reads from ThemeManager)
    enum Colors {
        private static var theme: ColorTheme { ThemeManager.shared.current }
        
        /// Page background
        static var background: Color { theme.background }
        
        /// Accent / brand color
        static var accent: Color { theme.accent }
        
        /// Positive / healthy indicator
        static var positive: Color { theme.positive }

        /// Negative / danger indicator
        static var negative: Color { theme.negative }

        /// Yellow warning — traffic light middle state
        static var yellowWarning: Color { theme.yellowWarning }

        /// Orbit / decorative lines
        static var orbitLine: Color { theme.orbitLine }

        /// Primary text
        static var textPrimary: Color { theme.textPrimary }
        
        /// Secondary text — muted
        static var textSecondary: Color { theme.textSecondary }
        
        /// Tertiary text — very subtle
        static var textTertiary: Color { theme.textTertiary }
        
        /// Card background
        static var card: Color { theme.card }
        
        /// Card border
        static var cardBorder: Color { theme.cardBorder }
        
        /// Warning — derived from accent
        static var warning: Color { theme.warning }
        
        /// Budget warning pulse
        static var budgetWarningPulse: Color { theme.budgetWarningPulse }
        
        /// Dot inactive
        static var dotInactive: Color { theme.dotInactive }
        
        /// Elevated card
        static var cardElevated: Color { theme.cardElevated }
        
        /// Divider line
        static var divider: Color { theme.divider }
        
        // MARK: Morandi Theme Palette
        /// Soft muted background tints for skill cards
        static var morandiPalette: [Color] { theme.morandiPalette }
        
        /// Deterministically pick a Morandi color based on skill title
        static func morandiColor(for title: String) -> Color {
            theme.morandiColor(for: title)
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
