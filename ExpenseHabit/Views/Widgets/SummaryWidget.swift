import SwiftUI
import SwiftData

/// 组合概览 Widget — 总费用 / 总时长 / 平均 CPH
struct SummaryWidget: View {
    let size: WidgetSize
    @Query(sort: \Hobby.createdAt, order: .reverse) private var hobbies: [Hobby]
    
    private var totalInvested: Double {
        hobbies.reduce(0) { $0 + $1.totalCost }
    }
    
    private var totalHrs: Double {
        hobbies.reduce(0) { $0 + $1.totalHours }
    }
    
    private var avgCPH: Double {
        totalHrs > 0 ? totalInvested / totalHrs : 0
    }
    
    var body: some View {
        switch size {
        case .small:
            smallView
        case .medium:
            mediumView
        case .large:
            largeView
        }
    }
    
    // MARK: - Small
    
    private var smallView: some View {
        VStack(spacing: Design.Spacing.sm) {
            Image(systemName: "chart.bar.xaxis")
                .font(.system(size: 20))
                .foregroundStyle(Design.Colors.textPrimary)
            Text("¥\(String(format: "%.0f", totalInvested))")
                .font(Design.Fonts.delta(size: 18))
                .foregroundStyle(Design.Colors.textPrimary)
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            Text("总费用")
                .font(Design.Fonts.label(size: 10))
                .foregroundStyle(Design.Colors.textTertiary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    // MARK: - Medium
    
    private var mediumView: some View {
        HStack(spacing: 0) {
            summaryCell(label: AppLocale.text(zhHans: "总费用", en: "Total cost"), value: "¥\(String(format: "%.0f", totalInvested))", icon: "💰")
            summaryCell(label: AppLocale.text(zhHans: "总时长", en: "Total hours"), value: "\(String(format: "%.0f", totalHrs))h", icon: "⏱")
            summaryCell(label: AppLocale.text(zhHans: "平均CPH", en: "Avg CPH"), value: "¥\(String(format: "%.1f", avgCPH))", icon: "📈")
            summaryCell(label: AppLocale.text(zhHans: "项目数", en: "Items"), value: "\(hobbies.count)", icon: "🎯")
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    // MARK: - Large
    
    private var largeView: some View {
        VStack(spacing: Design.Spacing.md) {
            // Summary row
            HStack(spacing: 0) {
                summaryCell(label: AppLocale.text(zhHans: "总费用", en: "Total cost"), value: "¥\(String(format: "%.0f", totalInvested))", icon: "💰")
                summaryCell(label: AppLocale.text(zhHans: "总时长", en: "Total hours"), value: "\(String(format: "%.0f", totalHrs))h", icon: "⏱")
                summaryCell(label: AppLocale.text(zhHans: "平均CPH", en: "Avg CPH"), value: "¥\(String(format: "%.1f", avgCPH))", icon: "📈")
                summaryCell(label: AppLocale.text(zhHans: "项目数", en: "Items"), value: "\(hobbies.count)", icon: "🎯")
            }
            
            Divider()
            
            // Mini ranking
            VStack(alignment: .leading, spacing: Design.Spacing.xs) {
                Text("效率排行")
                    .font(Design.Fonts.label(size: 11))
                    .foregroundStyle(Design.Colors.textTertiary)
                
                ForEach(Array(sortedHobbies.prefix(4).enumerated()), id: \.element.id) { index, skill in
                    HStack(spacing: Design.Spacing.sm) {
                        Text(rankIcon(index))
                            .font(.system(size: 12))
                        Text(skill.title)
                            .font(Design.Fonts.body(size: 13))
                            .foregroundStyle(Design.Colors.textPrimary)
                            .lineLimit(1)
                        Spacer()
                        Text(skill.cph.isInfinite ? "—" : "¥\(String(format: "%.0f", skill.cph))/h")
                            .font(Design.Fonts.label(size: 12))
                            .foregroundStyle(Design.Colors.textSecondary)
                            .monospacedDigit()
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }
    
    // MARK: - Helpers
    
    private var sortedHobbies: [Hobby] {
        hobbies.filter { !$0.cph.isInfinite && $0.cph > 0 }
            .sorted { $0.cph < $1.cph }
    }
    
    private func rankIcon(_ index: Int) -> String {
        switch index {
        case 0: return "🥇"
        case 1: return "🥈"
        case 2: return "🥉"
        default: return "·"
        }
    }
    
    private func summaryCell(label: String, value: String, icon: String) -> some View {
        VStack(spacing: 4) {
            Text(icon)
                .font(.system(size: 14))
            Text(value)
                .font(Design.Fonts.delta(size: 13))
                .foregroundStyle(Design.Colors.textPrimary)
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            Text(label)
                .font(Design.Fonts.label(size: 9))
                .foregroundStyle(Design.Colors.textTertiary)
        }
        .frame(maxWidth: .infinity)
    }
}
