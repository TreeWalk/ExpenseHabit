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
    
    // MARK: - CPH Cold-start Strategy
    
    /// Below this threshold, CPH should be treated as low-confidence cold-start data.
    static let cphDataCollectionHours: Double = 2
    /// Above this threshold, CPH can switch to raw value without smoothing.
    static let cphStableHours: Double = 10
    /// Bayesian-style prior to prevent extreme CPH when hours are tiny.
    static let cphPriorHours: Double = 5
    static let cphPriorPerHour: Double = 80
    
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
        softAssets.reduce(0) { total, asset in
            let duration = asset.duration
            guard duration.isFinite, duration > 0 else { return total }
            return total + duration
        }
    }
    
    var totalHours: Double {
        totalSeconds / 3600.0
    }
    
    /// 0.0...1.0 confidence for CPH reliability.
    var cphConfidence: Double {
        guard totalHours.isFinite, totalHours > 0 else { return 0 }
        return min(1, max(0, totalHours / Self.cphStableHours))
    }
    
    var isCPHDataCollecting: Bool {
        totalHours < Self.cphDataCollectionHours
    }
    
    private func smoothedCPH(forHours hours: Double) -> Double {
        let safeHours = max(0, hours)
        let priorCost = Self.cphPriorPerHour * Self.cphPriorHours
        let denominator = safeHours + Self.cphPriorHours
        guard denominator > 0 else { return 0 }
        return (totalCost + priorCost) / denominator
    }
    
    private func effectiveCPH(forHours hours: Double) -> Double {
        guard totalCost.isFinite, totalCost > 0 else { return 0 }
        guard hours.isFinite else { return 0 }
        let safeHours = max(0, hours)
        // If there's no valid observed time yet, keep a finite prior-based value.
        guard safeHours > 0 else { return Self.cphPriorPerHour }
        
        let raw = totalCost / safeHours
        let smooth = smoothedCPH(forHours: safeHours)
        if safeHours >= Self.cphStableHours, raw.isFinite {
            return raw
        }
        return smooth
    }
    
    /// Cost Per Hour — the core metric
    var cph: Double {
        effectiveCPH(forHours: totalHours)
    }
    
    /// Realtime CPH including current active session
    func realtimeCPH(at now: Date = Date()) -> Double {
        var seconds = totalSeconds
        if isSessionActive {
            let elapsed = sessionElapsed(at: now)
            if elapsed.isFinite, elapsed > 0 {
                seconds += elapsed
            }
        }
        guard seconds.isFinite else { return 0 }
        let hours = seconds / 3600.0
        return effectiveCPH(forHours: hours)
    }
    
    /// Session elapsed time if active (accounts for pauses)
    func sessionElapsed(at now: Date = Date()) -> TimeInterval {
        guard isSessionActive else { return 0 }
        let safePaused = pausedElapsed.isFinite ? max(0, pausedElapsed) : 0
        if isPaused {
            // When paused, only return the accumulated time
            return safePaused
        }
        // When running: accumulated paused time + current running segment
        guard let start = sessionStartDate else { return safePaused }
        let running = now.timeIntervalSince(start)
        guard running.isFinite else { return safePaused }
        return max(0, safePaused + running)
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
    
    var description: String {
        switch self {
        case .explorer: return String(localized: "初次接触，正在探索这份热爱的魅力", bundle: AppLocale.bundle)
        case .practitioner: return String(localized: "渐入佳境，你已经投入了可观的时间", bundle: AppLocale.bundle)
        case .enthusiast: return String(localized: "极致热爱，这已经成为你生活的一部分", bundle: AppLocale.bundle)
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
        case .explorer: return "leaf.fill"
        case .practitioner: return "bolt.fill"
        case .enthusiast: return "flame.fill"
        }
    }
    
    var requiredHours: Double {
        switch self {
        case .explorer: return 0
        case .practitioner: return 10
        case .enthusiast: return 500
        }
    }
    
    var nextTier: AchievementTier? {
        switch self {
        case .explorer: return .practitioner
        case .practitioner: return .enthusiast
        case .enthusiast: return nil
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
