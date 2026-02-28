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

/// Single-card bento for achievement tier (session drop is shown in the end-session sheet)
/// Redesigned bento for achievement tier with progress and next stage info
struct BentoDeltaRow: View {
    let tier: AchievementTier
    let totalHours: Double
    
    var body: some View {
        VStack(alignment: .leading, spacing: Design.Spacing.md) {
            // Header: Title + Session Time
            HStack(spacing: 6) {
                Image(systemName: tier.systemIcon)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(Design.Colors.accent)
                Text(String(localized: "当前等级", bundle: AppLocale.bundle))
                    .font(Design.Fonts.label(size: 12))
                    .foregroundStyle(Design.Colors.textTertiary)
                Spacer()
                HStack(spacing: 4) {
                    Image(systemName: "timer")
                        .font(.system(size: 10))
                    let investedTemplate = String(localized: "%.1fh 投入", bundle: AppLocale.bundle)
                    Text(String(format: investedTemplate, locale: AppLocale.current, totalHours))
                        .monospacedDigit()
                }
                .font(Design.Fonts.label(size: 11))
                .foregroundStyle(Design.Colors.textTertiary)
            }
            
            HStack(alignment: .center, spacing: Design.Spacing.md) {
                // Left Part: Tier Name and Reason
                VStack(alignment: .leading, spacing: 4) {
                    Text(tier.localizedName)
                        .font(Design.Fonts.headline(size: 26))
                        .foregroundStyle(Design.Colors.textPrimary)
                    
                    Text(tier.description)
                        .font(Design.Fonts.label(size: 12))
                        .foregroundStyle(Design.Colors.textSecondary)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                }
                
                Spacer()
                
                // Right Part: Visual Badge
                ZStack {
                    Circle()
                        .fill(Design.Colors.accent.opacity(0.1))
                        .frame(width: 60, height: 60)
                    
                    Text(tier.icon)
                        .font(.system(size: 36))
                        .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
                }
            }
            
            Divider()
                .background(Design.Colors.divider.opacity(0.5))
            
            // Progress Section
            if let nextTier = tier.nextTier {
                let currentRequired = tier.requiredHours
                let nextRequired = nextTier.requiredHours
                let progress = min(1, max(0, (totalHours - currentRequired) / (nextRequired - currentRequired)))
                let remain = max(0, nextRequired - totalHours)
                
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        let nextTemplate = String(localized: "下一等级待解锁：%out", bundle: AppLocale.bundle)
                        let nextText = String(format: nextTemplate.replacingOccurrences(of: "%out", with: "%@"), nextTier.localizedName)
                        Text(nextText)
                            .font(Design.Fonts.label(size: 11))
                            .foregroundStyle(Design.Colors.textTertiary)
                        Spacer()
                        let remainTemplate = String(localized: "还需 %.1fh", bundle: AppLocale.bundle)
                        Text(String(format: remainTemplate, locale: AppLocale.current, remain))
                            .font(Design.Fonts.label(size: 11))
                            .foregroundStyle(Design.Colors.accent)
                            .monospacedDigit()
                    }
                    
                    // Simple progress bar
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule()
                                .fill(Design.Colors.textTertiary.opacity(0.1))
                            Capsule()
                                .fill(Design.Colors.accent.gradient)
                                .frame(width: geo.size.width * progress)
                        }
                    }
                    .frame(height: 6)
                }
            } else {
                // Max level reached
                HStack {
                    Image(systemName: "sparkles")
                        .foregroundStyle(Design.Colors.accent)
                    Text(String(localized: "你已经达到了这项热爱的巅峰等级！", bundle: AppLocale.bundle))
                        .font(Design.Fonts.label(size: 11))
                        .foregroundStyle(Design.Colors.textSecondary)
                    Spacer()
                }
                .padding(.vertical, 4)
            }
        }
        .padding(Design.Spacing.md)
        .background(
            ZStack {
                Design.Colors.card
                
                // Subtle Background Decoration
                GeometryReader { geo in
                    Image(systemName: tier.systemIcon)
                        .font(.system(size: 120, weight: .black))
                        .foregroundStyle(Design.Colors.accent.opacity(0.035))
                        .rotationEffect(.degrees(-15))
                        .offset(x: geo.size.width - 80, y: geo.size.height - 60)
                }
            }
        )
        .clipShape(RoundedRectangle(cornerRadius: Design.Radius.md))
        .overlay(
            RoundedRectangle(cornerRadius: Design.Radius.md)
                .stroke(Design.Colors.cardBorder.opacity(0.5), lineWidth: 0.5)
        )
        .shadow(color: .black.opacity(0.06), radius: 12, x: 0, y: 4)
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
    BentoDeltaRow(tier: .enthusiast, totalHours: 520)
        .padding()
        .background(Design.Colors.background)
}
