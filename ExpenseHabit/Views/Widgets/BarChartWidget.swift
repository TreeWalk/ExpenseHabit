import SwiftUI
import SwiftData

/// 活动统计柱状图 Widget — 最近 7 天活动时长
struct BarChartWidget: View {
    let size: WidgetSize
    @Query(sort: \Hobby.createdAt, order: .reverse) private var hobbies: [Hobby]
    
    /// Daily activity data for the last 7 days
    private var dailyData: [(label: String, hours: Double, isToday: Bool)] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        
        // Collect all soft assets
        let allSessions = hobbies.flatMap { $0.softAssets }
        
        return (0..<7).reversed().map { daysAgo in
            let date = calendar.date(byAdding: .day, value: -daysAgo, to: today)!
            let nextDate = calendar.date(byAdding: .day, value: 1, to: date)!
            
            let dayTotal = allSessions
                .filter { $0.date >= date && $0.date < nextDate }
                .reduce(0.0) { $0 + max(0, $1.duration) }
            
            let formatter = DateFormatter()
            formatter.locale = AppLocale.current
            formatter.setLocalizedDateFormatFromTemplate("EEEEE")
            let label = formatter.string(from: date)
            
            return (label: label, hours: dayTotal / 3600.0, isToday: daysAgo == 0)
        }
    }
    
    private var maxHours: Double {
        max(dailyData.map(\.hours).max() ?? 0, 0.5) // minimum scale of 0.5h
    }
    
    private var totalWeekHours: Double {
        dailyData.reduce(0) { $0 + $1.hours }
    }
    
    var body: some View {
        switch size {
        case .small:
            mediumView // barChart doesn't support small, but fallback
        case .medium:
            mediumView
        case .large:
            largeView
        }
    }
    
    // MARK: - Medium
    
    private var mediumView: some View {
        VStack(spacing: Design.Spacing.sm) {
            // Header
            HStack {
                Text("本周活动")
                    .font(Design.Fonts.label(size: 11))
                    .foregroundStyle(Design.Colors.textTertiary)
                Spacer()
                Text("\(String(format: "%.1f", totalWeekHours))h")
                    .font(Design.Fonts.delta(size: 12))
                    .foregroundStyle(Design.Colors.textPrimary)
                    .monospacedDigit()
            }
            
            // Bars
            HStack(alignment: .bottom, spacing: Design.Spacing.xs) {
                ForEach(Array(dailyData.enumerated()), id: \.offset) { _, day in
                    VStack(spacing: 2) {
                        RoundedRectangle(cornerRadius: 3)
                            .fill(day.isToday ? Design.Colors.accent : Design.Colors.positive.opacity(0.6))
                            .frame(height: barHeight(day.hours, maxHeight: 36))
                            .frame(maxWidth: .infinity)
                        
                        Text(day.label)
                            .font(.system(size: 8, weight: .medium, design: .rounded))
                            .foregroundStyle(day.isToday ? Design.Colors.accent : Design.Colors.textTertiary)
                    }
                }
            }
            .frame(maxHeight: .infinity, alignment: .bottom)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    // MARK: - Large
    
    private var largeView: some View {
        VStack(spacing: Design.Spacing.md) {
            // Header
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("活动统计")
                        .font(Design.Fonts.cardTitle(size: 14))
                        .foregroundStyle(Design.Colors.textPrimary)
                    Text("最近 7 天")
                        .font(Design.Fonts.label(size: 11))
                        .foregroundStyle(Design.Colors.textTertiary)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    Text("\(String(format: "%.1f", totalWeekHours))h")
                        .font(Design.Fonts.delta(size: 18))
                        .foregroundStyle(Design.Colors.textPrimary)
                        .monospacedDigit()
                    Text("总时长")
                        .font(Design.Fonts.label(size: 10))
                        .foregroundStyle(Design.Colors.textTertiary)
                }
            }
            
            // Bars with labels on top
            HStack(alignment: .bottom, spacing: Design.Spacing.sm) {
                ForEach(Array(dailyData.enumerated()), id: \.offset) { _, day in
                    VStack(spacing: 3) {
                        if day.hours > 0 {
                            Text(String(format: "%.1f", day.hours))
                                .font(.system(size: 8, weight: .medium, design: .monospaced))
                                .foregroundStyle(Design.Colors.textSecondary)
                                .lineLimit(1)
                                .minimumScaleFactor(0.5)
                        }
                        
                        RoundedRectangle(cornerRadius: 4)
                            .fill(
                                day.isToday
                                    ? Design.Colors.accent
                                    : (day.hours > 0
                                       ? Design.Colors.positive.opacity(0.6)
                                       : Design.Colors.dotInactive)
                            )
                            .frame(height: barHeight(day.hours, maxHeight: 80))
                            .frame(maxWidth: .infinity)
                        
                        Text(day.label)
                            .font(.system(size: 10, weight: .medium, design: .rounded))
                            .foregroundStyle(day.isToday ? Design.Colors.accent : Design.Colors.textTertiary)
                    }
                }
            }
            .frame(maxHeight: .infinity, alignment: .bottom)
            
            // Stats row
            HStack(spacing: 0) {
                statCell(label: AppLocale.text(zhHans: "活跃天数", en: "Active days"), value: AppLocale.text(zhHans: "\(dailyData.filter { $0.hours > 0 }.count)天", en: "\(dailyData.filter { $0.hours > 0 }.count)d"))
                statCell(label: AppLocale.text(zhHans: "日均", en: "Average"), value: "\(String(format: "%.1f", totalWeekHours / 7))h")
                statCell(label: AppLocale.text(zhHans: "最高", en: "Peak"), value: "\(String(format: "%.1f", dailyData.map(\.hours).max() ?? 0))h")
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }
    
    // MARK: - Helpers
    
    private func barHeight(_ hours: Double, maxHeight: CGFloat) -> CGFloat {
        guard maxHours > 0 else { return 4 }
        let ratio = hours / maxHours
        return max(4, CGFloat(ratio) * maxHeight)
    }
    
    private func statCell(label: String, value: String) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(Design.Fonts.delta(size: 12))
                .foregroundStyle(Design.Colors.textPrimary)
                .monospacedDigit()
            Text(label)
                .font(Design.Fonts.label(size: 9))
                .foregroundStyle(Design.Colors.textTertiary)
        }
        .frame(maxWidth: .infinity)
    }
}
