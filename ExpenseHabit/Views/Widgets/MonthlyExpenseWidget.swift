import SwiftUI
import SwiftData

/// 月度花费 Widget — 小组件显示当前月花费，中组件显示最近7个月柱状图
struct MonthlyExpenseWidget: View {
    let size: WidgetSize
    @Query(sort: \Hobby.createdAt, order: .reverse) private var hobbies: [Hobby]

    var body: some View {
        switch size {
        case .small:
            smallView
        case .medium:
            mediumView
        case .large:
            mediumView
        }
    }

    // MARK: - Data

    /// 聚合所有 hobby 的 hardAssets，按年-月分组，返回 (year, month, totalCost)
    private var monthlyTotals: [(year: Int, month: Int, total: Double)] {
        let calendar = Calendar.current
        var dict: [String: Double] = [:]

        for hobby in hobbies {
            for asset in hobby.hardAssets {
                let comps = calendar.dateComponents([.year, .month], from: asset.purchaseDate)
                guard let y = comps.year, let m = comps.month else { continue }
                let key = "\(y)-\(m)"
                dict[key, default: 0] += asset.cost
            }
        }

        // Sort descending by date
        return dict.compactMap { key, total -> (year: Int, month: Int, total: Double)? in
            let parts = key.split(separator: "-").compactMap { Int($0) }
            guard parts.count == 2 else { return nil }
            return (year: parts[0], month: parts[1], total: total)
        }
        .sorted {
            if $0.year != $1.year { return $0.year > $1.year }
            return $0.month > $1.month
        }
    }

    /// 当前月花费
    private var currentMonthTotal: Double {
        let comps = Calendar.current.dateComponents([.year, .month], from: Date())
        guard let y = comps.year, let m = comps.month else { return 0 }
        return monthlyTotals.first(where: { $0.year == y && $0.month == m })?.total ?? 0
    }

    /// 最近7个月数据（包含无数据的月份，填0），从旧→新排列
    private var last7MonthsData: [(label: String, total: Double, isCurrentMonth: Bool)] {
        let calendar = Calendar.current
        let today = Date()
        let todayComps = calendar.dateComponents([.year, .month], from: today)
        let currentYear = todayComps.year ?? 2026
        let currentMonth = todayComps.month ?? 1

        return (0..<7).reversed().map { monthsAgo in
            var comps = DateComponents()
            comps.year = currentYear
            comps.month = currentMonth - monthsAgo
            comps.day = 1
            let date = calendar.date(from: comps)!
            let normComps = calendar.dateComponents([.year, .month], from: date)
            let y = normComps.year ?? currentYear
            let m = normComps.month ?? currentMonth

            let total = monthlyTotals.first(where: { $0.year == y && $0.month == m })?.total ?? 0
            let label = monthLabel(for: date)
            let isCurrent = monthsAgo == 0

            return (label: label, total: total, isCurrentMonth: isCurrent)
        }
    }

    private var maxMonthlyTotal: Double {
        max(last7MonthsData.map(\.total).max() ?? 0, 1)
    }

    // MARK: - Color by Amount

    /// 根据消费金额占最大值的比例返回颜色
    private func barColor(for total: Double, isCurrentMonth: Bool) -> Color {
        if isCurrentMonth { return Design.Colors.accent }
        guard maxMonthlyTotal > 0 else { return Design.Colors.positive }
        let ratio = total / maxMonthlyTotal
        if ratio >= 0.8 {
            // 高消费 — 暖红
            return Color(red: 230/255, green: 80/255, blue: 70/255)
        } else if ratio >= 0.5 {
            // 中消费 — 橙黄
            return Color(red: 230/255, green: 160/255, blue: 50/255)
        } else if ratio >= 0.2 {
            // 低消费 — 蓝绿
            return Design.Colors.positive.opacity(0.85)
        } else {
            // 极低或无 — 暗灰
            return Design.Colors.dotInactive
        }
    }

    // MARK: - Small View (当前月)

    private var smallView: some View {
        VStack(spacing: Design.Spacing.sm) {
            // Month label
            Text(currentMonthLabel)
                .font(Design.Fonts.label(size: 10))
                .foregroundStyle(Design.Colors.textTertiary)

            // Amount
            (Text("¥")
                .font(Design.Fonts.label(size: 12))
                .foregroundStyle(Design.Colors.textSecondary)
            + Text(String(format: "%.0f", currentMonthTotal))
                .font(Design.Fonts.zenNumber(size: 28))
                .foregroundStyle(amountColor(currentMonthTotal))
                .monospacedDigit()
            )
            .lineLimit(1)
            .minimumScaleFactor(0.5)

            Text("本月花费")
                .font(Design.Fonts.label(size: 10))
                .foregroundStyle(Design.Colors.textTertiary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - Medium View (最近7个月)

    private var mediumView: some View {
        VStack(spacing: Design.Spacing.sm) {
            // Header
            HStack {
                Text("月度花费")
                    .font(Design.Fonts.label(size: 11))
                    .foregroundStyle(Design.Colors.textTertiary)
                Spacer()
                HStack(alignment: .firstTextBaseline, spacing: 1) {
                    Text("¥")
                        .font(Design.Fonts.label(size: 10))
                        .foregroundStyle(Design.Colors.textSecondary)
                    Text(String(format: "%.0f", currentMonthTotal))
                        .font(Design.Fonts.delta(size: 13))
                        .foregroundStyle(amountColor(currentMonthTotal))
                        .monospacedDigit()
                }
            }

            // Bar chart — 7 months
            HStack(alignment: .bottom, spacing: 0) {
                ForEach(Array(last7MonthsData.enumerated()), id: \.offset) { _, month in
                    VStack(spacing: 2) {
                        // Value label on the tallest bar
                        if month.total > 0 {
                            Text(compactAmount(month.total))
                                .font(.system(size: 7, weight: .medium, design: .rounded))
                                .foregroundStyle(Design.Colors.textSecondary)
                                .lineLimit(1)
                                .minimumScaleFactor(0.5)
                        } else {
                            // Invisible spacer to keep alignment
                            Text(" ")
                                .font(.system(size: 7))
                        }

                        // Bar
                        RoundedRectangle(cornerRadius: 3)
                            .fill(barColor(for: month.total, isCurrentMonth: month.isCurrentMonth))
                            .frame(height: barHeight(month.total, maxHeight: 36))
                            .frame(maxWidth: .infinity)
                            .overlay(
                                month.isCurrentMonth
                                    ? RoundedRectangle(cornerRadius: 3)
                                        .strokeBorder(Design.Colors.accent.opacity(0.4), lineWidth: 1)
                                    : nil
                            )

                        // Month label
                        Text(month.label)
                            .font(.system(size: 7, weight: .medium, design: .rounded))
                            .foregroundStyle(
                                month.isCurrentMonth
                                    ? Design.Colors.accent
                                    : Design.Colors.textTertiary
                            )
                            .lineLimit(1)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .frame(maxHeight: .infinity, alignment: .bottom)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - Helpers

    private var currentMonthLabel: String {
        let formatter = DateFormatter()
        formatter.locale = AppLocale.current
        formatter.setLocalizedDateFormatFromTemplate("yMMM")
        return formatter.string(from: Date())
    }

    private func monthLabel(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = AppLocale.current
        formatter.setLocalizedDateFormatFromTemplate(AppLocale.usesEnglish ? "MMM" : "M")
        return formatter.string(from: date)
    }

    private func barHeight(_ total: Double, maxHeight: CGFloat) -> CGFloat {
        guard maxMonthlyTotal > 0 else { return 4 }
        let ratio = total / maxMonthlyTotal
        return max(total > 0 ? 6 : 3, CGFloat(ratio) * maxHeight)
    }

    /// 金额简写：>10000 = 1.2w，否则原数
    private func compactAmount(_ amount: Double) -> String {
        if amount >= 10000 {
            return String(format: "%.1fw", amount / 10000)
        }
        return String(format: "%.0f", amount)
    }

    /// 金额颜色：越高越暖
    private func amountColor(_ amount: Double) -> Color {
        if amount >= maxMonthlyTotal * 0.8 && maxMonthlyTotal > 1 {
            return Color(red: 230/255, green: 80/255, blue: 70/255)
        } else if amount >= maxMonthlyTotal * 0.5 && maxMonthlyTotal > 1 {
            return Color(red: 230/255, green: 160/255, blue: 50/255)
        }
        return Design.Colors.positive
    }
}
