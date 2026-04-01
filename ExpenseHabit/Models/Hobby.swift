import Foundation
import SwiftData

struct HobbyCardMetrics {
    let cph: Double
    let totalHours: Double
    let hardAssetCount: Int
}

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
    
    /// Cold-start smoothing threshold. Below this, CPH uses 1h as denominator.
    static let cphDataCollectionHours: Double = 1
    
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
    
    /// 从创建日期到当前的坚持天数（按自然日，最少 1 天）
    func persistedDays(at now: Date = Date(), calendar: Calendar = .autoupdatingCurrent) -> Int {
        let startDay = calendar.startOfDay(for: createdAt)
        let nowDay = calendar.startOfDay(for: now)
        let diff = calendar.dateComponents([.day], from: startDay, to: nowDay).day ?? 0
        return max(1, diff + 1)
    }
    
    func persistedDaysText(at now: Date = Date()) -> String {
        let days = persistedDays(at: now)
        return AppLocale.text(zhHans: "已坚持\(days)天", en: "\(days)-day streak")
    }
    
    var isCPHDataCollecting: Bool {
        totalHours < Self.cphDataCollectionHours
    }
    
    private func effectiveCPH(forHours hours: Double) -> Double {
        effectiveCPH(totalCost: totalCost, forHours: hours)
    }
    
    private func effectiveCPH(totalCost: Double, forHours hours: Double) -> Double {
        guard totalCost.isFinite, totalCost > 0 else { return 0 }
        guard hours.isFinite else { return 0 }
        let safeHours = max(0, hours)
        let effectiveHours = max(Self.cphDataCollectionHours, safeHours)
        let value = totalCost / effectiveHours
        return value.isFinite ? value : 0
    }
    
    /// Lightweight aggregate for list cards to avoid redundant per-frame recomputation.
    func cardMetrics(at now: Date = Date()) -> HobbyCardMetrics {
        let safeTotalCost = hardAssets.reduce(0) { $0 + $1.cost }
        let baseSeconds = softAssets.reduce(0) { total, asset in
            let duration = asset.duration
            guard duration.isFinite, duration > 0 else { return total }
            return total + duration
        }
        let safeBaseSeconds = baseSeconds.isFinite ? max(0, baseSeconds) : 0
        
        var realtimeSeconds = safeBaseSeconds
        if isSessionActive {
            let elapsed = sessionElapsed(at: now)
            if elapsed.isFinite, elapsed > 0 {
                realtimeSeconds += elapsed
            }
        }
        
        let realtimeHours = realtimeSeconds / 3600.0
        return HobbyCardMetrics(
            cph: effectiveCPH(totalCost: safeTotalCost, forHours: realtimeHours),
            totalHours: safeBaseSeconds / 3600.0,
            hardAssetCount: hardAssets.count
        )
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
        let now = Date()
        isSessionActive = true
        isPaused = false
        pausedElapsed = 0
        sessionStartDate = now
        SessionRecoveryManager.saveCheckpoint(for: self, at: now)
    }
    
    func pauseSession() {
        guard isSessionActive, !isPaused, let start = sessionStartDate else { return }
        let now = Date()
        // Accumulate the running segment into pausedElapsed
        pausedElapsed += now.timeIntervalSince(start)
        isPaused = true
        sessionStartDate = nil  // Clear; will be set again on resume
        SessionRecoveryManager.saveCheckpoint(for: self, at: now)
    }
    
    func resumeSession() {
        guard isSessionActive, isPaused else { return }
        let now = Date()
        isPaused = false
        sessionStartDate = now  // New running segment starts now
        SessionRecoveryManager.saveCheckpoint(for: self, at: now)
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
        SessionRecoveryManager.clearCheckpoint(for: self)
    }
    
    /// Ends an in-flight session during cold start recovery and saves it as an auto-closed record.
    /// Uses the last persisted checkpoint to avoid counting time after an unexpected termination.
    @discardableResult
    func endSessionDueToUnexpectedExit() -> Bool {
        guard isSessionActive else { return false }
        
        let checkpoint = SessionRecoveryManager.checkpointDate(for: self) ?? sessionStartDate ?? Date()
        let safePaused = pausedElapsed.isFinite ? max(0, pausedElapsed) : 0
        
        let runningSegment: TimeInterval
        if isPaused {
            runningSegment = 0
        } else if let start = sessionStartDate {
            let raw = checkpoint.timeIntervalSince(start)
            runningSegment = raw.isFinite ? max(0, raw) : 0
        } else {
            runningSegment = 0
        }
        
        let duration = max(0, safePaused + runningSegment)
        let sessionTitle = String(localized: "异常退出自动结束", bundle: AppLocale.bundle)
        let newSoftAsset = SoftAsset(title: sessionTitle, duration: duration, date: checkpoint)
        newSoftAsset.skill = self
        softAssets.append(newSoftAsset)
        
        isSessionActive = false
        isPaused = false
        pausedElapsed = 0
        sessionStartDate = nil
        SessionRecoveryManager.clearCheckpoint(for: self)
        return true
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
