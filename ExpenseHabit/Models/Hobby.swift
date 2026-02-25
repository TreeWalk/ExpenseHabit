import Foundation
import SwiftData

@Model
final class Hobby {
    var title: String
    var emoji: String = "" // User-selected emoji icon
    var valueIndex: Int // 1...10
    var createdAt: Date
    
    @Relationship(deleteRule: .cascade, inverse: \HardAsset.skill)
    var hardAssets: [HardAsset] = []
    
    @Relationship(deleteRule: .cascade, inverse: \SoftAsset.skill)
    var softAssets: [SoftAsset] = []
    
    @Relationship(deleteRule: .cascade)
    var enjoymentHistory: [EnjoymentLog] = []
    
    // Session tracking (moved here from previous flat model)
    var isSessionActive: Bool
    var sessionStartDate: Date?
    
    // Pause support for Live Activity
    var isPaused: Bool = false
    /// Accumulated seconds from before the current running segment (paused time)
    var pausedElapsed: TimeInterval = 0
    
    /// Default emoji shown when user hasn't picked one
    static let defaultEmoji = "🎯"
    
    /// The emoji to display — falls back to default if empty
    var displayEmoji: String {
        emoji.isEmpty ? Self.defaultEmoji : emoji
    }
    
    init(title: String, emoji: String = "", valueIndex: Int = 5) {
        self.title = title
        self.emoji = emoji
        self.valueIndex = min(max(valueIndex, 1), 10)
        self.createdAt = Date()
        self.isSessionActive = false
        self.sessionStartDate = nil
        self.isPaused = false
        self.pausedElapsed = 0
        
        // Log the initial value
        let initialLog = EnjoymentLog(date: Date(), score: self.valueIndex, note: "Initial Expectation")
        self.enjoymentHistory = [initialLog]
    }
    
    // MARK: - Computed Properties
    
    var totalCost: Double {
        hardAssets.reduce(0) { $0 + $1.cost }
    }
    
    var totalSeconds: Double {
        softAssets.reduce(0) { $0 + $1.duration }
    }
    
    var totalHours: Double {
        totalSeconds / 3600.0
    }
    
    /// Cost Per Hour — the core metric
    var cph: Double {
        let cost = totalCost
        let hours = totalHours
        guard hours > 0 else { return cost > 0 ? .infinity : 0 }
        return cost / hours
    }
    
    /// Realtime CPH including current active session
    func realtimeCPH(at now: Date = Date()) -> Double {
        var seconds = totalSeconds
        if isSessionActive {
            seconds += sessionElapsed(at: now)
        }
        let hours = seconds / 3600.0
        guard hours > 0 else { return totalCost > 0 ? .infinity : 0 }
        return totalCost / hours
    }
    
    /// Session elapsed time if active (accounts for pauses)
    func sessionElapsed(at now: Date = Date()) -> TimeInterval {
        guard isSessionActive else { return 0 }
        if isPaused {
            // When paused, only return the accumulated time
            return pausedElapsed
        }
        // When running: accumulated paused time + current running segment
        guard let start = sessionStartDate else { return pausedElapsed }
        return pausedElapsed + now.timeIntervalSince(start)
    }
    
    /// Achievement tier based on total hours
    var achievementTier: AchievementTier {
        let hours = totalHours
        if hours >= 500 { return .enthusiast }
        if hours >= 10 { return .practitioner }
        return .explorer
    }
    
    // MARK: - Actions
    
    func startSession() {
        guard !isSessionActive else { return }
        isSessionActive = true
        isPaused = false
        pausedElapsed = 0
        sessionStartDate = Date()
    }
    
    func pauseSession() {
        guard isSessionActive, !isPaused, let start = sessionStartDate else { return }
        // Accumulate the running segment into pausedElapsed
        pausedElapsed += Date().timeIntervalSince(start)
        isPaused = true
        sessionStartDate = nil  // Clear; will be set again on resume
    }
    
    func resumeSession() {
        guard isSessionActive, isPaused else { return }
        isPaused = false
        sessionStartDate = Date()  // New running segment starts now
    }
    
    func endSession(title: String? = nil) {
        guard isSessionActive else { return }
        let duration = sessionElapsed(at: Date())
        let sessionTitle = title ?? String(localized: "计时练习", bundle: AppLocale.bundle)
        let newSoftAsset = SoftAsset(title: sessionTitle, duration: duration, date: Date())
        newSoftAsset.skill = self
        softAssets.append(newSoftAsset)
        
        isSessionActive = false
        isPaused = false
        pausedElapsed = 0
        sessionStartDate = nil
    }
    
    /// Dynamic Enjoyment Update
    func updateEnjoyment(score: Int, note: String? = nil) {
        let validScore = min(max(score, 1), 10)
        self.valueIndex = validScore
        let log = EnjoymentLog(date: Date(), score: validScore, note: note)
        log.skill = self
        enjoymentHistory.append(log)
    }
}

// MARK: - Achievement Tier

enum AchievementTier: String, CaseIterable {
    case explorer
    case practitioner
    case enthusiast
    
    var localizedName: String {
        switch self {
        case .explorer: return String(localized: "尝鲜者", bundle: AppLocale.bundle)
        case .practitioner: return String(localized: "实践者", bundle: AppLocale.bundle)
        case .enthusiast: return String(localized: "发烧友", bundle: AppLocale.bundle)
        }
    }
    
    var icon: String {
        switch self {
        case .explorer: return "🌱"
        case .practitioner: return "⚡️"
        case .enthusiast: return "🔥"
        }
    }
    
    /// SF Symbol name for the tier — unified icon system
    var systemIcon: String {
        switch self {
        case .explorer: return "leaf"
        case .practitioner: return "bolt.fill"
        case .enthusiast: return "flame.fill"
        }
    }
    
    var hours: String {
        switch self {
        case .explorer: return String(localized: "< 10h", bundle: AppLocale.bundle)
        case .practitioner: return String(localized: "10 ~ 500h", bundle: AppLocale.bundle)
        case .enthusiast: return String(localized: "> 500h", bundle: AppLocale.bundle)
        }
    }
}
