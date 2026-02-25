import SwiftUI

/// Bento-style delta card showing session metrics
struct BentoDeltaCard: View {
    let title: String
    let systemIcon: String
    let content: AnyView
    
    init<Content: View>(title: String, systemIcon: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.systemIcon = systemIcon
        self.content = AnyView(content())
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: Design.Spacing.sm) {
            HStack(spacing: 6) {
                Image(systemName: systemIcon)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Design.Colors.textSecondary)
                Text(title)
                    .font(Design.Fonts.label())
                    .foregroundStyle(Design.Colors.textSecondary)
            }
            
            content
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .bentoCard()
    }
}

/// Two-column bento layout for session delta info
struct BentoDeltaRow: View {
    let sessionDrop: Double
    let tier: AchievementTier
    let totalHours: Double
    
    var body: some View {
        HStack(spacing: Design.Spacing.sm) {
            // Left: Session drop
            BentoDeltaCard(title: "本次已降低", systemIcon: "arrow.down.right") {
                DeltaNumberView(value: sessionDrop, showArrow: true)
            }
            
            // Right: Achievement tier
            BentoDeltaCard(title: "当前等级", systemIcon: tier.systemIcon) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(tier.localizedName)
                        .font(Design.Fonts.cardTitle())
                        .foregroundStyle(Design.Colors.textPrimary)
                    Text("\(String(format: "%.1f", totalHours))h 投入")
                        .font(Design.Fonts.label(size: 12))
                        .foregroundStyle(Design.Colors.textSecondary)
                }
            }
        }
    }
}

/// Coffee equivalence reference display
struct EquivalenceView: View {
    let drop: Double
    
    private var equivalence: String {
        if drop <= 0 { return String(localized: "开始计时吧", bundle: AppLocale.bundle) }
        let coffees = drop / 30.0 // ¥30 per coffee
        if coffees >= 1 {
            return String(localized: "已抵消 \(Int(coffees)) 杯咖啡 ☕", bundle: AppLocale.bundle)
        } else {
            let percentOfCoffee = Int(coffees * 100)
            return String(localized: "已抵消 \(percentOfCoffee)% 杯咖啡", bundle: AppLocale.bundle)
        }
    }
    
    var body: some View {
        Text(equivalence)
            .font(Design.Fonts.label(size: 12))
            .foregroundStyle(Design.Colors.textTertiary)
    }
}

#Preview {
    BentoDeltaRow(
        sessionDrop: 12.50,
        tier: .enthusiast,
        totalHours: 520
    )
    .padding()
    .background(Design.Colors.background)
}
