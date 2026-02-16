import SwiftUI
import SwiftData

/// 资产组合 — 参数网格视图
struct PortfolioView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Hobby.createdAt, order: .reverse) private var hobbies: [Hobby]
    @Query private var budgetList: [BudgetSettings]
    
    @State private var sortBy: SortOption = .cph
    
    private var budget: BudgetSettings? {
        budgetList.first
    }
    
    private var sortedHobbies: [Hobby] {
        switch sortBy {
        case .cph:
            return hobbies.sorted { $0.cph < $1.cph }
        case .hours:
            return hobbies.sorted { $0.totalHours > $1.totalHours }
        case .cost:
            return hobbies.sorted { $0.totalCost > $1.totalCost }
        case .value:
            return hobbies.sorted { $0.valueIndex > $1.valueIndex }
        }
    }
    
    var body: some View {
        ZStack {
            Design.Colors.background
                .ignoresSafeArea()
            
            if hobbies.isEmpty {
                emptyPortfolio
            } else {
                ScrollView {
                    VStack(spacing: Design.Spacing.md) {
                        // 预算 Banner
                        if let budget = budget {
                            budgetBanner(budget)
                        }
                        
                        // 排序
                        sortControls
                        
                        // 汇总
                        portfolioSummary
                        
                        // 参数网格
                        parameterGrid
                    }
                    .padding(Design.Spacing.md)
                }
            }
        }
        .navigationTitle("资产组合")
    }
    
    // MARK: - Empty State
    
    private var emptyPortfolio: some View {
        VStack(spacing: Design.Spacing.lg) {
            Text("📊")
                .font(.system(size: 64))
            Text("添加你的第一个爱好\n开始构建热爱资产组合")
                .font(Design.Fonts.body())
                .foregroundStyle(Design.Colors.textSecondary)
                .multilineTextAlignment(.center)
        }
    }
    
    // MARK: - Budget Banner
    
    private func budgetBanner(_ budget: BudgetSettings) -> some View {
        HStack(spacing: Design.Spacing.sm) {
            TrafficLightView(status: budget.trafficLight, size: 10)
            
            Text(budget.statusMessage)
                .font(Design.Fonts.label(size: 13))
                .foregroundStyle(bannerColor(for: budget.trafficLight))
            
            Spacer()
            
            Text("余额 ¥\(String(format: "%.0f", budget.remaining))")
                .font(Design.Fonts.delta(size: 14))
                .foregroundStyle(budget.isHealthy ? Design.Colors.positive : Design.Colors.accent)
                .monospacedDigit()
        }
        .padding(Design.Spacing.sm + 4)
        .background(bannerBackground(for: budget.trafficLight))
        .clipShape(RoundedRectangle(cornerRadius: Design.Radius.sm))
    }
    
    private func bannerColor(for light: TrafficLight) -> Color {
        switch light {
        case .green: return Design.Colors.positive
        case .yellow: return Color(red: 180/255, green: 140/255, blue: 30/255)
        case .red: return Design.Colors.accent
        }
    }
    
    private func bannerBackground(for light: TrafficLight) -> Color {
        switch light {
        case .green: return Design.Colors.positive.opacity(0.08)
        case .yellow: return Color(red: 230/255, green: 180/255, blue: 60/255).opacity(0.08)
        case .red: return Design.Colors.accent.opacity(0.08)
        }
    }
    
    // MARK: - Sort Controls
    
    private var sortControls: some View {
        HStack(spacing: Design.Spacing.sm) {
            ForEach(SortOption.allCases, id: \.self) { option in
                Button(action: { withAnimation { sortBy = option } }) {
                    Text(option.label)
                        .font(Design.Fonts.label(size: 12))
                        .foregroundStyle(sortBy == option ? Design.Colors.card : Design.Colors.textSecondary)
                        .padding(.horizontal, Design.Spacing.sm + 4)
                        .padding(.vertical, Design.Spacing.xs + 2)
                        .background(sortBy == option ? Design.Colors.textPrimary : Design.Colors.card)
                        .clipShape(Capsule())
                        .overlay(
                            Capsule()
                                .stroke(Design.Colors.cardBorder, lineWidth: sortBy == option ? 0 : 1)
                        )
                }
            }
            Spacer()
        }
    }
    
    // MARK: - Portfolio Summary
    
    private var portfolioSummary: some View {
        let totalInvested = hobbies.reduce(0) { $0 + $1.totalCost }
        let totalHrs = hobbies.reduce(0) { $0 + $1.totalHours }
        let avgCPH = totalHrs > 0 ? totalInvested / totalHrs : 0
        
        return HStack(spacing: Design.Spacing.sm) {
            summaryCell(label: "总投资", value: "¥\(String(format: "%.0f", totalInvested))", icon: "💰")
            summaryCell(label: "总时长", value: "\(String(format: "%.0f", totalHrs))h", icon: "⏱")
            summaryCell(label: "平均CPH", value: "¥\(String(format: "%.1f", avgCPH))", icon: "📈")
            summaryCell(label: "项目数", value: "\(hobbies.count)", icon: "🎯")
        }
    }
    
    private func summaryCell(label: String, value: String, icon: String) -> some View {
        VStack(spacing: 4) {
            Text(icon)
                .font(.system(size: 16))
            Text(value)
                .font(Design.Fonts.delta(size: 14))
                .foregroundStyle(Design.Colors.textPrimary)
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text(label)
                .font(Design.Fonts.label(size: 10))
                .foregroundStyle(Design.Colors.textTertiary)
        }
        .frame(maxWidth: .infinity)
        .bentoCard()
    }
    
    // MARK: - Parameter Grid
    
    private var parameterGrid: some View {
        VStack(spacing: 0) {
            // 表头
            HStack(spacing: 0) {
                gridHeader("名称", flex: 2)
                gridHeader("CPH")
                gridHeader("时长")
                gridHeader("爽感")
                gridHeader("等级")
            }
            .padding(.vertical, Design.Spacing.sm)
            .background(Design.Colors.textPrimary.opacity(0.04))
            
            Divider()
            
            // 数据行
            ForEach(sortedHobbies) { hobby in
                HStack(spacing: 0) {
                    // 名称
                    HStack(spacing: 4) {
                        if hobby.isSessionActive {
                            Circle()
                                .fill(Design.Colors.positive)
                                .frame(width: 6, height: 6)
                        }
                        Text(hobby.displayEmoji)
                            .font(.system(size: 12))
                        Text(hobby.title)
                            .font(Design.Fonts.body(size: 13))
                            .foregroundStyle(Design.Colors.textPrimary)
                            .lineLimit(1)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .frame(maxWidth: .infinity)
                    
                    // CPH
                    Text(hobby.cph.isInfinite ? "—" : "¥\(String(format: "%.0f", hobby.cph))")
                        .font(Design.Fonts.label(size: 12))
                        .foregroundStyle(Design.Colors.textPrimary)
                        .monospacedDigit()
                        .frame(maxWidth: .infinity)
                    
                    // 时长
                    Text("\(String(format: "%.1f", hobby.totalHours))h")
                        .font(Design.Fonts.label(size: 12))
                        .foregroundStyle(Design.Colors.textSecondary)
                        .monospacedDigit()
                        .frame(maxWidth: .infinity)
                    
                    // 爽感 — 微型点位
                    HStack(spacing: 1.5) {
                        ForEach(1...10, id: \.self) { i in
                            Circle()
                                .fill(i <= hobby.valueIndex ? Design.Colors.accent : Design.Colors.dotInactive)
                                .frame(width: 4, height: 4)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    
                    // 等级
                    Text(hobby.achievementTier.icon)
                        .font(.system(size: 14))
                        .frame(maxWidth: .infinity)
                }
                .padding(.vertical, Design.Spacing.sm)
                
                Divider()
            }
        }
        .bentoCard()
    }
    
    private func gridHeader(_ text: String, flex: Int = 1) -> some View {
        Text(text)
            .font(Design.Fonts.label(size: 11))
            .foregroundStyle(Design.Colors.textTertiary)
            .frame(maxWidth: .infinity)
    }
}

// MARK: - Sort Option

enum SortOption: String, CaseIterable {
    case cph, hours, cost, value
    
    var label: String {
        switch self {
        case .cph: return "CPH"
        case .hours: return "时长"
        case .cost: return "费用"
        case .value: return "爽感"
        }
    }
}
