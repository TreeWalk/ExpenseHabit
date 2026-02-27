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
            
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .bentoCard()
    }
}

/// Two-column bento layout for session delta info
struct BentoDeltaRow: View {
    let sessionDrop: Double
    let cphConfidence: Double
    let tier: AchievementTier
    let totalHours: Double
    
    var body: some View {
        HStack(alignment: .top, spacing: Design.Spacing.sm) {
            // Left: Session drop
            BentoDeltaCard(title: "本次已降低", systemIcon: "arrow.down.right") {
                VStack(alignment: .leading, spacing: 2) {
                    DeltaNumberView(value: sessionDrop, showArrow: true)
                    if cphConfidence < 0.3 {
                        Text("数据采集中")
                            .font(Design.Fonts.label(size: 12))
                            .foregroundStyle(Design.Colors.textTertiary)
                    } else if sessionDrop > 0 {
                        EquivalenceView(drop: sessionDrop)
                    } else {
                        Text("开始计时吧")
                            .font(Design.Fonts.label(size: 12))
                            .foregroundStyle(Design.Colors.textTertiary)
                    }
                }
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
        .fixedSize(horizontal: false, vertical: true)
    }
}

/// Coffee equivalence reference display
struct EquivalenceView: View {
    let drop: Double
    
    private var equivalence: String {
        guard drop.isFinite, drop > 0 else {
            return String(localized: "开始计时吧", bundle: AppLocale.bundle)
        }

        let coffees = drop / 30.0 // ¥30 per coffee
        guard coffees.isFinite, coffees > 0 else {
            return String(localized: "开始计时吧", bundle: AppLocale.bundle)
        }

        if coffees >= 1 {
            let safeCount = min(Int.max, max(0, Int(coffees.rounded(.down))))
            let template = String(localized: "已抵消 %d 杯咖啡 ☕", bundle: AppLocale.bundle)
            return String(format: template, locale: AppLocale.current, safeCount)
        } else {
            let percentOfCoffee = min(99, max(0, Int((coffees * 100).rounded(.down))))
            let template = String(localized: "已抵消 %d%% 杯咖啡", bundle: AppLocale.bundle)
            return String(format: template, locale: AppLocale.current, percentOfCoffee)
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
        cphConfidence: 0.8,
        tier: .enthusiast,
        totalHours: 520
    )
    .padding()
    .background(Design.Colors.background)
}
