import Foundation
import SwiftData

// MARK: - Widget Type

enum WidgetType: String, CaseIterable, Codable {
    case budgetStatus = "budget_status"
    case hobbyCPH = "hobby_cph"
    case portfolioSummary = "portfolio_summary"
    case activeSession = "active_session"
    case hobbyList = "hobby_list"
    case quickAction = "quick_action"
    case topHobby = "top_hobby"
    case hobbyDetail = "hobby_detail"
    
    var displayName: String {
        switch self {
        case .budgetStatus: return "预算状态"
        case .hobbyCPH: return "爱好 CPH"
        case .portfolioSummary: return "组合概览"
        case .activeSession: return "活跃计时"
        case .hobbyList: return "爱好列表"
        case .quickAction: return "快捷操作"
        case .topHobby: return "效率排行"
        case .hobbyDetail: return "爱好详情"
        }
    }
    
    var icon: String {
        switch self {
        case .budgetStatus: return "🚦"
        case .hobbyCPH: return "💰"
        case .portfolioSummary: return "📊"
        case .activeSession: return "⏱"
        case .hobbyList: return "📋"
        case .quickAction: return "⚡️"
        case .topHobby: return "🏆"
        case .hobbyDetail: return "🎯"
        }
    }
    
    var description: String {
        switch self {
        case .budgetStatus: return "月度预算红绿灯与余额"
        case .hobbyCPH: return "单个爱好的实时 CPH"
        case .portfolioSummary: return "总投资 / 总时长 / 平均 CPH"
        case .activeSession: return "当前正在计时的爱好"
        case .hobbyList: return "爱好列表快速预览"
        case .quickAction: return "快速添加爱好或开始计时"
        case .topHobby: return "CPH 最优的爱好排名"
        case .hobbyDetail: return "展示单个爱好的完整信息"
        }
    }
    
    /// Available sizes for each widget type
    var supportedSizes: [WidgetSize] {
        switch self {
        case .budgetStatus: return [.small, .medium, .large]
        case .hobbyCPH: return [.small, .medium]
        case .portfolioSummary: return [.small, .medium, .large]
        case .activeSession: return [.small, .medium]
        case .hobbyList: return [.medium, .large]
        case .quickAction: return [.small, .medium]
        case .topHobby: return [.medium, .large]
        case .hobbyDetail: return [.small, .medium, .large]
        }
    }
    
    /// Whether this widget type requires binding to a specific hobby
    var needsHobbyBinding: Bool {
        switch self {
        case .hobbyDetail, .hobbyCPH: return true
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
        case .small: return "小"
        case .medium: return "中"
        case .large: return "大"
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
    
    /// For hobbyCPH widget — which hobby to display (by title)
    var boundHobbyTitle: String?
    
    init(type: WidgetType, size: WidgetSize, position: Int, boundHobbyTitle: String? = nil) {
        self.widgetTypeRaw = type.rawValue
        self.sizeRaw = size.rawValue
        self.position = position
        self.isVisible = true
        self.boundHobbyTitle = boundHobbyTitle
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
            WidgetConfig(type: .hobbyList, size: .large, position: 4),
        ]
    }
}
