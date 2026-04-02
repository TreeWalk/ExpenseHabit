import Foundation
import SwiftData

@Model
final class SoftAsset {
    var title: String
    var duration: TimeInterval // Seconds
    var date: Date
    
    /// true = 手动补录，false = 系统计时（默认）
    var isManual: Bool = false
    
    var skill: Hobby?
    
    init(title: String, duration: TimeInterval, date: Date = Date(), isManual: Bool = false) {
        self.title = title
        self.duration = duration
        self.date = date
        self.isManual = isManual
    }
    
    var durationFormatted: String {
        let safeDuration = duration.isFinite ? max(0, duration) : 0
        let totalSeconds = Int(safeDuration.rounded(.down))
        if totalSeconds < 60 {
            return String(format: "%ds", totalSeconds)
        }
        let h = totalSeconds / 3600
        let m = (totalSeconds % 3600) / 60
        if h > 0 {
            return String(format: "%dh %02dm", h, m)
        }
        return String(format: "%dm", m)
    }
    
    /// SF Symbol 图标名称，用于区分来源
    var sourceIcon: String {
        isManual ? "pencil.circle.fill" : "timer"
    }
    
    /// 来源标签文本
    var sourceLabel: String {
        isManual
            ? String(localized: "手动记录", bundle: AppLocale.bundle)
            : String(localized: "计时记录", bundle: AppLocale.bundle)
    }
}
