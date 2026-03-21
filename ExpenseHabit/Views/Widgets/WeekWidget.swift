import SwiftUI
import SwiftData

/// 本周概览 Widget — 7 天活动打卡
struct WeekWidget: View {
    let size: WidgetSize
    @Query(sort: \Hobby.createdAt, order: .reverse) private var hobbies: [Hobby]
    
    private struct DayData: Identifiable {
        let id = UUID()
        let label: String
        let date: Date
        let hours: Double
        let isToday: Bool
        let skills: [String] // skill titles active on this day
    }
    
    private var weekData: [DayData] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        
        // Find Monday of this week (use .monday for ISO standard)
        let weekday = calendar.component(.weekday, from: today)
        let daysFromMonday = (weekday + 5) % 7 // Monday = 0
        let monday = calendar.date(byAdding: .day, value: -daysFromMonday, to: today)!
        
        let allSessions = hobbies.flatMap { hobby in
            hobby.softAssets.map { (session: $0, skillTitle: hobby.title) }
        }
        
        let formatter = DateFormatter()
        formatter.locale = AppLocale.current
        let rawLabels = formatter.veryShortStandaloneWeekdaySymbols ?? formatter.veryShortWeekdaySymbols ?? ["S", "M", "T", "W", "T", "F", "S"]
        let weekdayLabels = rawLabels.count == 7 ? Array(rawLabels[1...6]) + [rawLabels[0]] : ["M", "T", "W", "T", "F", "S", "S"]
        
        return (0..<7).map { dayOffset in
            let date = calendar.date(byAdding: .day, value: dayOffset, to: monday)!
            let nextDate = calendar.date(byAdding: .day, value: 1, to: date)!
            
            let daySessions = allSessions.filter { $0.session.date >= date && $0.session.date < nextDate }
            let totalHours = daySessions.reduce(0.0) { $0 + max(0, $1.session.duration) } / 3600.0
            let skills = Array(Set(daySessions.map(\.skillTitle)))
            
            return DayData(
                label: weekdayLabels[dayOffset],
                date: date,
                hours: totalHours,
                isToday: calendar.isDate(date, inSameDayAs: today),
                skills: skills
            )
        }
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
            HStack {
                Text("本周")
                    .font(Design.Fonts.label(size: 11))
                    .foregroundStyle(Design.Colors.textTertiary)
                Spacer()
                let activeDays = weekData.filter { $0.hours > 0 }.count
                Text("\(activeDays)/7 天")
                    .font(Design.Fonts.delta(size: 12))
                    .foregroundStyle(Design.Colors.textPrimary)
                    .monospacedDigit()
            }
            
            HStack(spacing: Design.Spacing.sm) {
                ForEach(weekData) { day in
                    VStack(spacing: 4) {
                        // Activity circle
                        ZStack {
                            Circle()
                                .fill(day.hours > 0
                                      ? Design.Colors.positive.opacity(0.15)
                                      : Design.Colors.dotInactive.opacity(0.3))
                                .frame(width: 28, height: 28)
                            
                            if day.hours > 0 {
                                Circle()
                                    .fill(Design.Colors.positive)
                                    .frame(width: 8, height: 8)
                            }
                        }
                        .overlay(
                            day.isToday ?
                                Circle()
                                    .stroke(Design.Colors.accent, lineWidth: 2)
                                    .frame(width: 30, height: 30)
                                : nil
                        )
                        
                        // Day label
                        Text(day.label)
                            .font(.system(size: 9, weight: .medium, design: .rounded))
                            .foregroundStyle(day.isToday ? Design.Colors.accent : Design.Colors.textTertiary)
                        
                        // Mini hours
                        if day.hours > 0 {
                            Text(String(format: "%.0f", day.hours * 60) + "m")
                                .font(.system(size: 7, weight: .medium, design: .monospaced))
                                .foregroundStyle(Design.Colors.textSecondary)
                        } else {
                            Text("-")
                                .font(.system(size: 7, design: .monospaced))
                                .foregroundStyle(Design.Colors.textTertiary.opacity(0.5))
                        }
                    }
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    // MARK: - Large
    
    private var largeView: some View {
        VStack(spacing: Design.Spacing.md) {
            // Week dots
            HStack(spacing: Design.Spacing.sm) {
                ForEach(weekData) { day in
                    VStack(spacing: 4) {
                        ZStack {
                            Circle()
                                .fill(day.hours > 0
                                      ? Design.Colors.positive.opacity(0.15)
                                      : Design.Colors.dotInactive.opacity(0.3))
                                .frame(width: 32, height: 32)
                            
                            if day.hours > 0 {
                                Circle()
                                    .fill(Design.Colors.positive)
                                    .frame(width: 10, height: 10)
                            }
                        }
                        .overlay(
                            day.isToday ?
                                Circle()
                                    .stroke(Design.Colors.accent, lineWidth: 2)
                                    .frame(width: 34, height: 34)
                                : nil
                        )
                        
                        Text(day.label)
                            .font(.system(size: 10, weight: .medium, design: .rounded))
                            .foregroundStyle(day.isToday ? Design.Colors.accent : Design.Colors.textTertiary)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            
            Divider()
            
            // Today's activity skills
            VStack(alignment: .leading, spacing: Design.Spacing.xs) {
                let todayData = weekData.first(where: \.isToday)
                
                Text("今日活动")
                    .font(Design.Fonts.label(size: 11))
                    .foregroundStyle(Design.Colors.textTertiary)
                
                if let today = todayData, !today.skills.isEmpty {
                    ForEach(today.skills, id: \.self) { skill in
                        HStack(spacing: Design.Spacing.sm) {
                            Circle()
                                .fill(Design.Colors.morandiColor(for: skill))
                                .frame(width: 6, height: 6)
                            Text(skill)
                                .font(Design.Fonts.body(size: 12))
                                .foregroundStyle(Design.Colors.textPrimary)
                                .lineLimit(1)
                        }
                    }
                    
                    Text(String(format: "%.1fh", today.hours))
                        .font(Design.Fonts.delta(size: 14))
                        .foregroundStyle(Design.Colors.positive)
                        .monospacedDigit()
                } else {
                    Text("今天还没有活动记录")
                        .font(Design.Fonts.body(size: 12))
                        .foregroundStyle(Design.Colors.textTertiary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }
}
