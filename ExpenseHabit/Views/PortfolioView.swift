import SwiftUI
import SwiftData

/// 资产组合 — 重构后的参数视图
struct PortfolioView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Hobby.createdAt, order: .reverse) private var hobbies: [Hobby]
    @Query private var budgetList: [BudgetSettings]
    
    @State private var sortBy: SortOption = .cph
    @State private var breatheOpacity: Double = 0.6
    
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
                        
                        // 排序 — 极简下划线切换
                        sortControls
                        
                        // 汇总 — Hero CPH + 次要指标
                        portfolioSummary
                        
                        // 去表格化列表
                        skillList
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
            AnimatedEmojiView(emoji: "🎯", size: 72)
            Text("添加你的第一个技能\n开始构建热爱资产组合")
                .font(Design.Fonts.body())
                .foregroundStyle(Design.Colors.textSecondary)
                .multilineTextAlignment(.center)
        }
    }
    
    // MARK: - Budget Banner (动态呼吸灯)
    
    private func budgetBanner(_ budget: BudgetSettings) -> some View {
        let isWarning = budget.trafficLight == .yellow
        let isDanger = budget.trafficLight == .red
        
        return HStack(spacing: Design.Spacing.sm) {
            // 状态圆点 — 带可选呼吸灯
            Circle()
                .fill(bannerDotColor(for: budget.trafficLight))
                .frame(width: 8, height: 8)
                .shadow(
                    color: bannerDotColor(for: budget.trafficLight).opacity(isWarning || isDanger ? 0.6 : 0),
                    radius: isWarning || isDanger ? 6 : 0
                )
                .opacity(isWarning ? breatheOpacity : 1.0)
            
            Text(budget.statusMessage)
                .font(Design.Fonts.label(size: 13))
                .foregroundStyle(bannerColor(for: budget.trafficLight))
            
            Spacer()
            
            // 余额 — 进度条 + 数字
            HStack(spacing: Design.Spacing.sm) {
                // 微型进度条
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(Design.Colors.dotInactive.opacity(0.5))
                            .frame(height: 4)
                        
                        Capsule()
                            .fill(
                                LinearGradient(
                                    colors: budgetGradientColors(for: budget.trafficLight),
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(
                                width: min(geo.size.width * budget.usageRatio, geo.size.width),
                                height: 4
                            )
                            .animation(.spring(response: 0.5, dampingFraction: 0.7), value: budget.usageRatio)
                    }
                }
                .frame(width: 48, height: 4)
                
                Text("¥\(String(format: "%.0f", budget.remaining))")
                    .font(Design.Fonts.statNumber(size: 14))
                    .foregroundStyle(budget.isHealthy ? Design.Colors.positive : Design.Colors.accent)
                    .monospacedDigit()
            }
        }
        .padding(.horizontal, Design.Spacing.md)
        .padding(.vertical, Design.Spacing.sm + 4)
        .background(
            RoundedRectangle(cornerRadius: Design.Radius.sm)
                .fill(bannerBackground(for: budget.trafficLight))
                .overlay(
                    RoundedRectangle(cornerRadius: Design.Radius.sm)
                        .stroke(bannerBorderColor(for: budget.trafficLight), lineWidth: 0.5)
                )
        )
        .onAppear {
            if isWarning || isDanger {
                withAnimation(.easeInOut(duration: 1.6).repeatForever(autoreverses: true)) {
                    breatheOpacity = 1.0
                }
            }
        }
    }
    
    private func bannerDotColor(for light: TrafficLight) -> Color {
        switch light {
        case .green: return Design.Colors.positive
        case .yellow: return Design.Colors.budgetWarningPulse
        case .red: return Design.Colors.accent
        }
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
        case .green: return Design.Colors.positive.opacity(0.06)
        case .yellow: return Design.Colors.budgetWarningPulse.opacity(0.06)
        case .red: return Design.Colors.accent.opacity(0.06)
        }
    }
    
    private func bannerBorderColor(for light: TrafficLight) -> Color {
        switch light {
        case .green: return Design.Colors.positive.opacity(0.2)
        case .yellow: return Design.Colors.budgetWarningPulse.opacity(0.3)
        case .red: return Design.Colors.accent.opacity(0.3)
        }
    }
    
    private func budgetGradientColors(for light: TrafficLight) -> [Color] {
        switch light {
        case .green:
            return [Design.Colors.positive.opacity(0.6), Design.Colors.positive]
        case .yellow:
            return [Design.Colors.positive.opacity(0.5), Design.Colors.budgetWarningPulse]
        case .red:
            return [Design.Colors.budgetWarningPulse, Design.Colors.accent]
        }
    }
    
    // MARK: - Sort Controls (极简下划线切换)
    
    private var sortControls: some View {
        HStack(spacing: Design.Spacing.lg) {
            ForEach(SortOption.allCases, id: \.self) { option in
                Button(action: {
                    HapticManager.selectionChanged()
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        sortBy = option
                    }
                }) {
                    VStack(spacing: 6) {
                        Text(option.label)
                            .font(Design.Fonts.label(size: 13))
                            .fontWeight(sortBy == option ? .semibold : .regular)
                            .foregroundStyle(
                                sortBy == option
                                    ? Design.Colors.textPrimary
                                    : Design.Colors.textTertiary
                            )
                        
                        // 底部下划线
                        Rectangle()
                            .fill(sortBy == option ? Design.Colors.textPrimary : .clear)
                            .frame(height: 2)
                            .clipShape(Capsule())
                    }
                }
            }
            Spacer()
        }
        .padding(.top, Design.Spacing.xs)
    }
    
    // MARK: - Portfolio Summary (Hero + 次要)
    
    private var portfolioSummary: some View {
        let totalInvested = hobbies.reduce(0) { $0 + $1.totalCost }
        let totalHrs = hobbies.reduce(0) { $0 + $1.totalHours }
        let avgCPH = totalHrs > 0 ? totalInvested / totalHrs : 0
        
        return VStack(spacing: Design.Spacing.sm) {
            // Hero Card: 平均 CPH
            heroCPHCard(cph: avgCPH)
            
            // 三个次要指标
            HStack(spacing: Design.Spacing.sm) {
                statCell(label: "总费用", value: "¥\(String(format: "%.0f", totalInvested))", icon: "💰")
                statCell(label: "总时长", value: "\(String(format: "%.0f", totalHrs))h", icon: "⏱")
                statCell(label: "项目数", value: "\(hobbies.count)", icon: "🎯")
            }
        }
    }
    
    /// Hero CPH Card — 暖色大卡片
    private func heroCPHCard(cph: Double) -> some View {
        // 暖奶白：比背景 #f0eee6 略浅，带微暖色调
        let heroCardBg = Color(red: 247/255, green: 244/255, blue: 236/255)
        
        return VStack(spacing: Design.Spacing.sm) {
            // 标签
            HStack(spacing: 4) {
                Text("📈")
                    .font(.system(size: 14))
                Text("平均 Cost Per Hour")
                    .font(Design.Fonts.label(size: 12))
                    .foregroundStyle(Design.Colors.textTertiary)
                Spacer()
            }
            
            // 核心数字
            HStack(alignment: .top, spacing: 0) {
                Text("¥")
                    .font(Design.Fonts.label(size: 18))
                    .foregroundStyle(Design.Colors.textSecondary)
                    .padding(.top, 8)
                
                Text(cph.isInfinite || cph.isNaN ? "—" : String(format: "%.1f", cph))
                    .font(Design.Fonts.heroNumber())
                    .foregroundStyle(Design.Colors.textPrimary)
                    .monospacedDigit()
                
                Text("/h")
                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                    .foregroundStyle(Design.Colors.textTertiary)
                    .baselineOffset(20)
                    .padding(.leading, 2)
                
                Spacer()
            }
        }
        .padding(Design.Spacing.md + 4)
        .background(heroCardBg)
        .clipShape(RoundedRectangle(cornerRadius: Design.Radius.md))
        .overlay(
            RoundedRectangle(cornerRadius: Design.Radius.md)
                .stroke(Design.Colors.cardBorder.opacity(0.3), lineWidth: 0.5)
        )
        .shadow(color: .black.opacity(0.04), radius: 12, x: 0, y: 4)
    }
    
    /// 次要指标卡片
    private func statCell(label: String, value: String, icon: String) -> some View {
        VStack(spacing: 6) {
            Text(icon)
                .font(.system(size: 14))
            
            Text(value)
                .font(Design.Fonts.statNumber())
                .foregroundStyle(Design.Colors.textPrimary)
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            
            Text(label)
                .font(Design.Fonts.label(size: 10))
                .foregroundStyle(Design.Colors.textTertiary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, Design.Spacing.md)
        .background(Design.Colors.card)
        .clipShape(RoundedRectangle(cornerRadius: Design.Radius.md))
        .overlay(
            RoundedRectangle(cornerRadius: Design.Radius.md)
                .stroke(Design.Colors.cardBorder.opacity(0.4), lineWidth: 0.5)
        )
        .shadow(color: .black.opacity(0.04), radius: 8, x: 0, y: 3)
    }
    
    // MARK: - Hobby List (去表格化)
    
    private var skillList: some View {
        VStack(spacing: Design.Spacing.sm) {
            ForEach(sortedHobbies) { skill in
                skillRow(skill)
            }
        }
    }
    
    /// 单行技能卡片 — 去表格化设计
    private func skillRow(_ skill: Hobby) -> some View {
        // 暖奶白色行背景 — 跟页面背景同色系但略浅
        let rowBg = Color(red: 247/255, green: 244/255, blue: 236/255)
        
        return HStack(spacing: Design.Spacing.md) {
            // 左侧：Emoji + 名称 + 等级
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    AnimatedEmojiView(emoji: skill.displayEmoji, size: 18,
                                      isAnimating: skill.isSessionActive && !skill.isPaused)
                    
                    Text(skill.title)
                        .font(Design.Fonts.cardTitle(size: 15))
                        .foregroundStyle(Design.Colors.textPrimary)
                        .lineLimit(1)
                    
                    if skill.isSessionActive {
                        Circle()
                            .fill(Design.Colors.positive)
                            .frame(width: 6, height: 6)
                            .shadow(color: Design.Colors.positive.opacity(0.6), radius: 3)
                    }
                }
                
                // 等级 + 时长
                HStack(spacing: 6) {
                    AnimatedEmojiView(emoji: skill.achievementTier.icon, size: 12, isAnimating: false)
                    Text("\(String(format: "%.1f", skill.totalHours))h")
                        .font(Design.Fonts.label(size: 11))
                        .foregroundStyle(Design.Colors.textTertiary)
                }
            }
            
            Spacer()
            
            // 右侧：CPH + 爽感圆点
            VStack(alignment: .trailing, spacing: 6) {
                // CPH
                HStack(alignment: .top, spacing: 0) {
                    Text("¥")
                        .font(Design.Fonts.label(size: 10))
                        .foregroundStyle(Design.Colors.textSecondary)
                        .padding(.top, 2)
                    Text(skill.cph.isInfinite ? "—" : String(format: "%.0f", skill.cph))
                        .font(Design.Fonts.statNumber(size: 16))
                        .foregroundStyle(Design.Colors.textPrimary)
                        .monospacedDigit()
                    Text("/h")
                        .font(.system(size: 8, weight: .semibold, design: .rounded))
                        .foregroundStyle(Design.Colors.textTertiary)
                        .baselineOffset(10)
                }
                
                // 爽感圆点指示器
                HStack(spacing: 3) {
                    Text("爽")
                        .font(.system(size: 9, weight: .medium, design: .rounded))
                        .foregroundStyle(Design.Colors.textTertiary)
                    WeightIndicator(valueIndex: skill.valueIndex, dotSize: 4)
                }
            }
        }
        .padding(Design.Spacing.md)
        .background(rowBg)
        .clipShape(RoundedRectangle(cornerRadius: Design.Radius.md))
        .overlay(
            RoundedRectangle(cornerRadius: Design.Radius.md)
                .stroke(Design.Colors.cardBorder.opacity(0.3), lineWidth: 0.5)
        )
        .shadow(color: .black.opacity(0.03), radius: 6, x: 0, y: 2)
    }
    
    // (heatBar and heatGradient removed — now using WeightIndicator dots)
}

// MARK: - Sort Option

enum SortOption: String, CaseIterable {
    case cph, hours, cost, value
    
    var label: String {
        switch self {
        case .cph: return "CPH"
        case .hours: return String(localized: "时长", bundle: AppLocale.bundle)
        case .cost: return String(localized: "费用", bundle: AppLocale.bundle)
        case .value: return String(localized: "爽感", bundle: AppLocale.bundle)
        }
    }
}


