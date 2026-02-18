import Foundation
import SwiftData

/// Monthly budget settings — the Safety Threshold
@Model
final class BudgetSettings {
    var monthlyBudget: Double          // 月度溢价额度
    var currentMonthSpent: Double      // 本月已花费
    var lastResetMonth: Int            // 上次重置的月份 (1-12)
    var lastResetYear: Int             // 上次重置的年份
    
    init(monthlyBudget: Double = 5000) {
        self.monthlyBudget = monthlyBudget
        self.currentMonthSpent = 0
        let now = Calendar.current.dateComponents([.month, .year], from: Date())
        self.lastResetMonth = now.month ?? 1
        self.lastResetYear = now.year ?? 2026
    }
    
    // MARK: - Computed
    
    /// Remaining budget for the month
    var remaining: Double {
        autoResetIfNewMonth()
        return max(0, monthlyBudget - currentMonthSpent)
    }
    
    /// Whether budget is healthy (green light)
    var isHealthy: Bool {
        remaining > 0
    }
    
    /// Budget usage ratio (0.0 - 1.0+)
    var usageRatio: Double {
        guard monthlyBudget > 0 else { return 0 }
        return currentMonthSpent / monthlyBudget
    }
    
    /// Traffic light status
    var trafficLight: TrafficLight {
        if usageRatio >= 1.0 { return .red }
        if usageRatio >= 0.8 { return .yellow }
        return .green
    }
    
    /// Status message based on traffic light
    var statusMessage: String {
        switch trafficLight {
        case .green:
            return String(localized: "Buy it if you love it", bundle: AppLocale.bundle)
        case .yellow:
            return String(localized: "月度额度即将用尽", bundle: AppLocale.bundle)
        case .red:
            return String(localized: "额度已耗尽 · CPH 过高警告", bundle: AppLocale.bundle)
        }
    }
    
    // MARK: - Actions
    
    /// Record a spending amount
    func recordSpending(_ amount: Double) {
        autoResetIfNewMonth()
        currentMonthSpent += amount
    }
    
    /// Auto-reset if we've entered a new month
    private func autoResetIfNewMonth() {
        let now = Calendar.current.dateComponents([.month, .year], from: Date())
        let currentMonth = now.month ?? 1
        let currentYear = now.year ?? 2026
        
        if currentMonth != lastResetMonth || currentYear != lastResetYear {
            currentMonthSpent = 0
            lastResetMonth = currentMonth
            lastResetYear = currentYear
        }
    }
}

// MARK: - Traffic Light

enum TrafficLight: String {
    case green, yellow, red
}
