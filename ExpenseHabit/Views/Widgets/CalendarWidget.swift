import SwiftUI
import SwiftData

/// 活动日历 Widget — GitHub 风格月度热力图
struct CalendarWidget: View {
    let size: WidgetSize
    @Query(sort: \Hobby.createdAt, order: .reverse) private var hobbies: [Hobby]
    
    private var calendar: Calendar { Calendar.current }
    
    private var today: Date { calendar.startOfDay(for: Date()) }
    
    /// Current month's date range
    private var monthInterval: (start: Date, end: Date) {
        let comps = calendar.dateComponents([.year, .month], from: today)
        let start = calendar.date(from: comps)!
        let end = calendar.date(byAdding: DateComponents(month: 1, day: -1), to: start)!
        return (start, end)
    }
    
    /// Daily hours for the current month
    private var dailyHours: [Int: Double] {
        let (monthStart, _) = monthInterval
        let nextMonth = calendar.date(byAdding: .month, value: 1, to: monthStart)!
        
        let allSessions = hobbies.flatMap { $0.softAssets }
            .filter { $0.date >= monthStart && $0.date < nextMonth }
        
        var result: [Int: Double] = [:]
        for session in allSessions {
            let day = calendar.component(.day, from: session.date)
            result[day, default: 0] += max(0, session.duration) / 3600.0
        }
        return result
    }
    
    private var maxDailyHours: Double {
        max(dailyHours.values.max() ?? 0, 0.5)
    }
    
    /// Days in current month
    private var daysInMonth: Int {
        calendar.range(of: .day, in: .month, for: monthInterval.start)!.count
    }
    
    /// Weekday of the 1st (0 = Monday ... 6 = Sunday)
    private var firstWeekdayOffset: Int {
        let weekday = calendar.component(.weekday, from: monthInterval.start)
        return (weekday + 5) % 7 // Convert to Monday = 0
    }
    
    /// Month title
    private var monthTitle: String {
        let formatter = DateFormatter()
        formatter.locale = AppLocale.current
        formatter.setLocalizedDateFormatFromTemplate("yMMM")
        return formatter.string(from: today)
    }

    private var weekdayLabels: [String] {
        let formatter = DateFormatter()
        formatter.locale = AppLocale.current
        let labels = formatter.veryShortStandaloneWeekdaySymbols ?? formatter.veryShortWeekdaySymbols ?? []
        guard labels.count == 7 else {
            return ["M", "T", "W", "T", "F", "S", "S"]
        }
        return Array(labels[1...6]) + [labels[0]]
    }
    
    /// Stats
    private var activeDays: Int {
        dailyHours.filter { $0.value > 0 }.count
    }
    
    private var totalMonthHours: Double {
        dailyHours.values.reduce(0, +)
    }
    
    /// Longest streak in this month
    private var streak: Int {
        var maxStreak = 0
        var current = 0
        for day in 1...daysInMonth {
            if (dailyHours[day] ?? 0) > 0 {
                current += 1
                maxStreak = max(maxStreak, current)
            } else {
                current = 0
            }
        }
        return maxStreak
    }
    
    var body: some View {
        switch size {
        case .small:
            mediumView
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
                Text(monthTitle)
                    .font(Design.Fonts.label(size: 12))
                    .foregroundStyle(Design.Colors.textPrimary)
                Spacer()
                Text(AppLocale.text(zhHans: "\(activeDays)天活跃", en: "\(activeDays) active days"))
                    .font(Design.Fonts.label(size: 10))
                    .foregroundStyle(Design.Colors.textTertiary)
            }
            
            calendarGrid(cellSize: 12, spacing: 2)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }
    
    // MARK: - Large
    
    private var largeView: some View {
        VStack(spacing: Design.Spacing.md) {
            // Header
            HStack {
                Text(monthTitle)
                    .font(Design.Fonts.cardTitle(size: 14))
                    .foregroundStyle(Design.Colors.textPrimary)
                Spacer()
            }
            
            // Weekday labels
            HStack(spacing: 3) {
                ForEach(weekdayLabels, id: \.self) { label in
                    Text(label)
                        .font(.system(size: 9, weight: .medium, design: .rounded))
                        .foregroundStyle(Design.Colors.textTertiary)
                        .frame(maxWidth: .infinity)
                }
            }
            
            calendarGrid(cellSize: 18, spacing: 3)
            
            Divider()
            
            // Stats row
            HStack(spacing: 0) {
                statCell(label: AppLocale.text(zhHans: "活跃天数", en: "Active days"), value: "\(activeDays)")
                statCell(label: AppLocale.text(zhHans: "总时长", en: "Total hours"), value: String(format: "%.1fh", totalMonthHours))
                statCell(label: AppLocale.text(zhHans: "最长连续", en: "Best streak"), value: AppLocale.text(zhHans: "\(streak)天", en: "\(streak)d"))
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }
    
    // MARK: - Calendar Grid
    
    private func calendarGrid(cellSize: CGFloat, spacing: CGFloat) -> some View {
        let totalCells = firstWeekdayOffset + daysInMonth
        let rows = (totalCells + 6) / 7
        let todayDay = calendar.component(.day, from: today)
        
        return VStack(spacing: spacing) {
            ForEach(0..<rows, id: \.self) { row in
                HStack(spacing: spacing) {
                    ForEach(0..<7, id: \.self) { col in
                        let cellIndex = row * 7 + col
                        let day = cellIndex - firstWeekdayOffset + 1
                        
                        if day >= 1 && day <= daysInMonth {
                            let hours = dailyHours[day] ?? 0
                            let intensity = hours > 0 ? min(1.0, hours / maxDailyHours) : 0
                            
                            RoundedRectangle(cornerRadius: 2)
                                .fill(cellColor(intensity: intensity))
                                .frame(width: cellSize, height: cellSize)
                                .overlay(
                                    day == todayDay ?
                                        RoundedRectangle(cornerRadius: 2)
                                            .stroke(Design.Colors.accent, lineWidth: 1.5)
                                        : nil
                                )
                        } else {
                            RoundedRectangle(cornerRadius: 2)
                                .fill(Color.clear)
                                .frame(width: cellSize, height: cellSize)
                        }
                    }
                }
            }
        }
        .frame(maxWidth: .infinity)
    }
    
    // MARK: - Helpers
    
    private func cellColor(intensity: Double) -> Color {
        if intensity <= 0 {
            return Design.Colors.dotInactive.opacity(0.3)
        }
        // Gradient from light green to deep green based on intensity
        return Design.Colors.positive.opacity(0.2 + intensity * 0.6)
    }
    
    private func statCell(label: String, value: String) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(Design.Fonts.delta(size: 13))
                .foregroundStyle(Design.Colors.textPrimary)
                .monospacedDigit()
            Text(label)
                .font(Design.Fonts.label(size: 9))
                .foregroundStyle(Design.Colors.textTertiary)
        }
        .frame(maxWidth: .infinity)
    }
}
