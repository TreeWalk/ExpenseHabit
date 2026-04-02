import SwiftUI
import SwiftData

/// Widget 卡片容器 — 根据 WidgetConfig 渲染对应的 Widget
struct WidgetCardView: View {
    let config: WidgetConfig
    let isEditing: Bool
    let onRemove: () -> Void
    let onAddSkill: () -> Void
    
    private let watermarkSize: CGFloat = 20
    
    var body: some View {
        ZStack(alignment: .topLeading) {
            // Widget content with watermark
            ZStack(alignment: .bottomTrailing) {
                // Skill node watermark
                Image("skillicon")
                    .resizable()
                    .scaledToFit()
                    .frame(width: watermarkSize, height: watermarkSize)
                    .foregroundStyle(Design.Colors.textTertiary)
                    .opacity(0.15)
                    .padding(.trailing, 0)
                    .padding(.bottom, 0)
                
                // Main content
                widgetContent
                    .padding(Design.Spacing.md)
            }
            .frame(maxWidth: .infinity, minHeight: minHeight, maxHeight: maxHeight)
            .background(Design.Colors.card)
            .clipShape(RoundedRectangle(cornerRadius: Design.Radius.md))
            .overlay(
                RoundedRectangle(cornerRadius: Design.Radius.md)
                    .stroke(Design.Colors.cardBorder, lineWidth: 1)
            )
            
            // Remove button in edit mode
            if isEditing {
                Button(action: onRemove) {
                    ZStack {
                        Circle()
                            .fill(Design.Colors.negative)
                            .frame(width: 22, height: 22)
                        Image(systemName: "minus")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(Design.Colors.card)
                    }
                }
                .offset(x: -6, y: -6)
            }
        }
    }
    
    // MARK: - Content Router
    
    @ViewBuilder
    private var widgetContent: some View {
        switch config.widgetType {
        case .budgetStatus:
            BudgetWidget(size: config.size)
        case .skillCPH:
            SkillCPHWidget(size: config.size, boundSkillTitle: config.boundSkillTitle)
        case .portfolioSummary:
            SummaryWidget(size: config.size)
        case .activeSession:
            ActiveSessionWidget(size: config.size)
        case .skillList:
            SkillListWidget(size: config.size)
        case .quickAction:
            QuickActionWidget(size: config.size, onAddSkill: onAddSkill)
        case .topSkill:
            TopSkillWidget(size: config.size)
        case .skillDetail:
            SkillDetailWidget(size: config.size, boundSkillTitle: config.boundSkillTitle)
        case .pieChart:
            PieChartWidget(size: config.size)
        case .barChart:
            BarChartWidget(size: config.size)
        case .weekOverview:
            WeekWidget(size: config.size)
        case .calendarHeatmap:
            CalendarWidget(size: config.size)
        case .quickRecord:
            QuickRecordWidget(size: config.size)
        case .quickStart:
            QuickStartWidget(size: config.size)
        case .monthlyExpense:
            MonthlyExpenseWidget(size: config.size)
        }
    }
    
    // MARK: - Size
    
    private var minHeight: CGFloat {
        switch config.size {
        case .small: return 120
        case .medium: return 100
        case .large: return 240
        }
    }
    
    private var maxHeight: CGFloat {
        switch config.size {
        case .small: return 140
        case .medium: return 120
        case .large: return 300
        }
    }
}
