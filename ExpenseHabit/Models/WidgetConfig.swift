import Foundation
import SwiftData

// MARK: - Widget Type

enum WidgetType: String, CaseIterable, Codable {
    case budgetStatus = "budget_status"
    case skillCPH = "skill_cph"
    case portfolioSummary = "portfolio_summary"
    case activeSession = "active_session"
    case skillList = "skill_list"
    case quickAction = "quick_action"
    case topSkill = "top_skill"
    case skillDetail = "skill_detail"
    case pieChart = "pie_chart"
    case barChart = "bar_chart"
    case weekOverview = "week_overview"
    case calendarHeatmap = "calendar_heatmap"
    case quickRecord = "quick_record"
    case quickStart = "quick_start"
    case monthlyExpense = "monthly_expense"
    
    var displayName: String {
        switch self {
        case .budgetStatus: return String(localized: "预算状态", bundle: AppLocale.bundle)
        case .skillCPH: return String(localized: "技能 CPH", bundle: AppLocale.bundle)
        case .portfolioSummary: return String(localized: "组合概览", bundle: AppLocale.bundle)
        case .activeSession: return String(localized: "活跃计时", bundle: AppLocale.bundle)
        case .skillList: return String(localized: "技能列表", bundle: AppLocale.bundle)
        case .quickAction: return String(localized: "快捷操作", bundle: AppLocale.bundle)
        case .topSkill: return String(localized: "效率排行", bundle: AppLocale.bundle)
        case .skillDetail: return String(localized: "技能详情", bundle: AppLocale.bundle)
        case .pieChart: return String(localized: "费用分布", bundle: AppLocale.bundle)
        case .barChart: return String(localized: "活动统计", bundle: AppLocale.bundle)
        case .weekOverview: return String(localized: "本周概览", bundle: AppLocale.bundle)
        case .calendarHeatmap: return String(localized: "活动日历", bundle: AppLocale.bundle)
        case .quickRecord: return String(localized: "快捷记录", bundle: AppLocale.bundle)
        case .quickStart: return String(localized: "快捷开始", bundle: AppLocale.bundle)
        case .monthlyExpense: return String(localized: "月度花费", bundle: AppLocale.bundle)
        }
    }
    
    var icon: String {
        switch self {
        case .budgetStatus: return "🚦"
        case .skillCPH: return "💰"
        case .portfolioSummary: return "📊"
        case .activeSession: return "⏱"
        case .skillList: return "📋"
        case .quickAction: return "⚡️"
        case .topSkill: return "🏆"
        case .skillDetail: return "🎯"
        case .pieChart: return "🥧"
        case .barChart: return "📊"
        case .weekOverview: return "📅"
        case .calendarHeatmap: return "🗓"
        case .quickRecord: return "📝"
        case .quickStart: return "🚀"
        case .monthlyExpense: return "💳"
        }
    }
    
    var description: String {
        switch self {
        case .budgetStatus: return String(localized: "月度预算红绿灯与余额", bundle: AppLocale.bundle)
        case .skillCPH: return String(localized: "单个技能的实时 CPH", bundle: AppLocale.bundle)
        case .portfolioSummary: return String(localized: "总费用 / 总时长 / 平均 CPH", bundle: AppLocale.bundle)
        case .activeSession: return String(localized: "当前正在计时的技能", bundle: AppLocale.bundle)
        case .skillList: return String(localized: "技能列表快速预览", bundle: AppLocale.bundle)
        case .quickAction: return String(localized: "快速添加技能或开始计时", bundle: AppLocale.bundle)
        case .topSkill: return String(localized: "CPH 最优的技能排名", bundle: AppLocale.bundle)
        case .skillDetail: return String(localized: "展示单个技能的完整信息", bundle: AppLocale.bundle)
        case .pieChart: return String(localized: "各技能费用分布饼状图", bundle: AppLocale.bundle)
        case .barChart: return String(localized: "最近 7 天活动时长柱状图", bundle: AppLocale.bundle)
        case .weekOverview: return String(localized: "本周 7 天活动概览", bundle: AppLocale.bundle)
        case .calendarHeatmap: return String(localized: "月度活动热力日历", bundle: AppLocale.bundle)
        case .quickRecord: return String(localized: "一键快速记录费用", bundle: AppLocale.bundle)
        case .quickStart: return String(localized: "快速选择技能开始计时", bundle: AppLocale.bundle)
        case .monthlyExpense: return String(localized: "当月花费与近7个月趋势", bundle: AppLocale.bundle)
        }
    }
    
    /// Available sizes for each widget type
    var supportedSizes: [WidgetSize] {
        switch self {
        case .budgetStatus: return [.small, .medium, .large]
        case .skillCPH: return [.small, .medium]
        case .portfolioSummary: return [.small, .medium, .large]
        case .activeSession: return [.small, .medium]
        case .skillList: return [.medium, .large]
        case .quickAction: return [.small, .medium]
        case .topSkill: return [.medium, .large]
        case .skillDetail: return [.small, .medium, .large]
        case .pieChart: return [.small, .medium, .large]
        case .barChart: return [.medium, .large]
        case .weekOverview: return [.medium, .large]
        case .calendarHeatmap: return [.medium, .large]
        case .quickRecord: return [.small, .medium]
        case .quickStart: return [.small, .medium]
        case .monthlyExpense: return [.small, .medium]
        }
    }
    
    /// Whether this widget type requires binding to a specific skill
    var needsSkillBinding: Bool {
        switch self {
        case .skillDetail, .skillCPH: return true
        default: return false
        }
    }
}


// MARK: - Widget Size

enum WidgetSize: String, CaseIterable, Codable {
    case small   // 1 column × 1 row
    case medium  // 2 columns × 1 row
    case large   // 2 columns × 2 rows
    
    var displayName: String {
        switch self {
        case .small: return String(localized: "小", bundle: AppLocale.bundle)
        case .medium: return String(localized: "中", bundle: AppLocale.bundle)
        case .large: return String(localized: "大", bundle: AppLocale.bundle)
        }
    }
    
    /// How many grid columns this widget spans
    var columnSpan: Int {
        switch self {
        case .small: return 1
        case .medium, .large: return 2
        }
    }
    
    /// Aspect ratio hint for height calculation
    var heightMultiplier: CGFloat {
        switch self {
        case .small: return 1.0
        case .medium: return 0.5   // half as tall relative to width
        case .large: return 1.0    // square relative to full width
        }
    }
}

// MARK: - Widget Config (SwiftData)

@Model
final class WidgetConfig {
    var widgetTypeRaw: String
    var sizeRaw: String
    var position: Int
    var isVisible: Bool
    
    /// For skillCPH widget — which skill to display (by title)
    var boundSkillTitle: String?
    
    init(type: WidgetType, size: WidgetSize, position: Int, boundSkillTitle: String? = nil) {
        self.widgetTypeRaw = type.rawValue
        self.sizeRaw = size.rawValue
        self.position = position
        self.isVisible = true
        self.boundSkillTitle = boundSkillTitle
    }
    
    // MARK: - Computed
    
    var widgetType: WidgetType {
        get { WidgetType(rawValue: widgetTypeRaw) ?? .quickAction }
        set { widgetTypeRaw = newValue.rawValue }
    }
    
    var size: WidgetSize {
        get { WidgetSize(rawValue: sizeRaw) ?? .small }
        set { sizeRaw = newValue.rawValue }
    }
    
    // MARK: - Default Layout
    
    static func defaultWidgets() -> [WidgetConfig] {
        [
            WidgetConfig(type: .budgetStatus, size: .medium, position: 0),
            WidgetConfig(type: .portfolioSummary, size: .medium, position: 1),
            WidgetConfig(type: .activeSession, size: .small, position: 2),
            WidgetConfig(type: .quickAction, size: .small, position: 3),
            WidgetConfig(type: .skillList, size: .large, position: 4),
        ]
    }
}
