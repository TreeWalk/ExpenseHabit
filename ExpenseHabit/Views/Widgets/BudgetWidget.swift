import SwiftUI
import SwiftData

/// 预算状态 Widget — 红绿灯 + 进度条 + 余额
struct BudgetWidget: View {
    let size: WidgetSize
    @Query private var budgetList: [BudgetSettings]
    
    private var budget: BudgetSettings? { budgetList.first }
    
    var body: some View {
        if let budget = budget {
            switch size {
            case .small:
                smallView(budget)
            case .medium:
                mediumView(budget)
            case .large:
                largeView(budget)
            }
        } else {
            placeholder
        }
    }
    
    // MARK: - Small
    
    private func smallView(_ budget: BudgetSettings) -> some View {
        VStack(spacing: Design.Spacing.sm) {
            TrafficLightView(status: budget.trafficLight, size: 10)
            
            Text("¥\(String(format: "%.0f", budget.remaining))")
                .font(Design.Fonts.delta(size: 22))
                .foregroundStyle(balanceColor(budget.remaining))
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            
            Text("月度余额")
                .font(Design.Fonts.label(size: 10))
                .foregroundStyle(Design.Colors.textTertiary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    // MARK: - Medium
    
    private func mediumView(_ budget: BudgetSettings) -> some View {
        VStack(alignment: .leading, spacing: Design.Spacing.sm) {
            HStack(spacing: Design.Spacing.sm) {
                TrafficLightView(status: budget.trafficLight, size: 10)
                Text(budget.statusMessage)
                    .font(Design.Fonts.label(size: 12))
                    .foregroundStyle(trafficColor(budget.trafficLight))
                    .lineLimit(1)
                Spacer()
            }
            
            // Progress bar
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 3)
                        .fill(Design.Colors.dotInactive)
                        .frame(height: 5)
                    RoundedRectangle(cornerRadius: 3)
                        .fill(trafficColor(budget.trafficLight))
                        .frame(width: min(geo.size.width * budget.usageRatio, geo.size.width), height: 5)
                }
            }
            .frame(height: 5)
            
            HStack {
                Text("已花费 ¥\(String(format: "%.0f", budget.currentMonthSpent))")
                    .font(Design.Fonts.label(size: 11))
                    .foregroundStyle(Design.Colors.textSecondary)
                Spacer()
                Text("剩余 ¥\(String(format: "%.0f", budget.remaining))")
                    .font(Design.Fonts.delta(size: 14))
                    .foregroundStyle(balanceColor(budget.remaining))
                    .monospacedDigit()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }
    
    // MARK: - Large
    
    private func largeView(_ budget: BudgetSettings) -> some View {
        VStack(alignment: .leading, spacing: Design.Spacing.md) {
            // Header
            HStack(spacing: Design.Spacing.sm) {
                TrafficLightView(status: budget.trafficLight, size: 12)
                Text("月度预算")
                    .font(Design.Fonts.cardTitle(size: 15))
                    .foregroundStyle(Design.Colors.textPrimary)
                Spacer()
                Text(budget.statusMessage)
                    .font(Design.Fonts.label(size: 11))
                    .foregroundStyle(trafficColor(budget.trafficLight))
            }
            
            // Big number
            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Text("¥")
                    .font(Design.Fonts.label(size: 16))
                    .foregroundStyle(Design.Colors.textSecondary)
                Text(String(format: "%.0f", budget.remaining))
                    .font(Design.Fonts.zenNumber(size: 36))
                    .foregroundStyle(balanceColor(budget.remaining))
                    .monospacedDigit()
                Text("剩余")
                    .font(Design.Fonts.label(size: 12))
                    .foregroundStyle(Design.Colors.textTertiary)
            }
            
            // Progress bar
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Design.Colors.dotInactive)
                        .frame(height: 6)
                    RoundedRectangle(cornerRadius: 4)
                        .fill(trafficColor(budget.trafficLight))
                        .frame(width: min(geo.size.width * budget.usageRatio, geo.size.width), height: 6)
                }
            }
            .frame(height: 6)
            
            // Stats row
            HStack(spacing: 0) {
                statCell(label: AppLocale.text(zhHans: "额度", en: "Budget"), value: "¥\(String(format: "%.0f", budget.monthlyBudget))", color: Design.Colors.textPrimary)
                statCell(label: AppLocale.text(zhHans: "已花费", en: "Spent"), value: "¥\(String(format: "%.0f", budget.currentMonthSpent))", color: Design.Colors.textSecondary)
                statCell(label: AppLocale.text(zhHans: "使用率", en: "Usage"), value: "\(Int(budget.usageRatio * 100))%", color: trafficColor(budget.trafficLight))
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }
    
    // MARK: - Helpers
    
    private var placeholder: some View {
        VStack(spacing: Design.Spacing.sm) {
            Text("🚦")
                .font(.system(size: 24))
            Text("未设置预算")
                .font(Design.Fonts.label(size: 12))
                .foregroundStyle(Design.Colors.textTertiary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    private func statCell(label: String, value: String, color: Color) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(Design.Fonts.delta(size: 14))
                .foregroundStyle(color)
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text(label)
                .font(Design.Fonts.label(size: 10))
                .foregroundStyle(Design.Colors.textTertiary)
        }
        .frame(maxWidth: .infinity)
    }
    
    private func trafficColor(_ light: TrafficLight) -> Color {
        switch light {
        case .green: return Design.Colors.positive
        case .yellow: return Color(red: 230/255, green: 180/255, blue: 60/255)
        case .red: return Design.Colors.accent
        }
    }
    
    private func balanceColor(_ remaining: Double) -> Color {
        if remaining > 0 {
            return Design.Colors.positive
        } else if remaining < 0 {
            return Design.Colors.accent
        } else {
            return Design.Colors.textTertiary
        }
    }
}
