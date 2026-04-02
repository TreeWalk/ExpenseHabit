import ActivityKit
import Foundation
import SwiftData

enum AppSettings {
    static let liveActivityEnabledKey = "liveActivityEnabled"
    static let profileAvatarDataKey = "profileAvatarData"

    static var isLiveActivityEnabled: Bool {
        let defaults = UserDefaults.standard
        if defaults.object(forKey: liveActivityEnabledKey) == nil {
            return true
        }
        return defaults.bool(forKey: liveActivityEnabledKey)
    }
}

/// 管理 Live Activity 的创建、更新和结束
/// 封装 ActivityKit API，供 SessionView 调用
@MainActor
final class LiveActivityManager {
    static let shared = LiveActivityManager()
    
    // Store multiple activities by stable model id (title can change during edit)
    private var activeActivities: [String: Activity<SessionActivityAttributes>] = [:]
    
    private init() {}
    
    // MARK: - Start
    
    /// 开始计时 Live Activity
    func startActivity(skill: Hobby) {
        guard AppSettings.isLiveActivityEnabled else {
            print("[LiveActivity] Disabled by settings")
            return
        }

        guard ActivityAuthorizationInfo().areActivitiesEnabled else {
            print("[LiveActivity] Activities not enabled")
            return
        }
        
        let skillKey = key(for: skill)
        
        // End existing activity for the same skill if any
        if let existing = activeActivities[skillKey] {
            Task { await existing.end(nil, dismissalPolicy: .immediate) }
        }
        
        let title = skill.title
        let emoji = skill.displayEmoji
        let now = Date()
        
        // Avoid blocking the main thread when requesting activity from the system service.
        Task.detached(priority: .utility) {
            let attributes = SessionActivityAttributes(startTime: now)
            let state = SessionActivityAttributes.ContentState(
                skillTitle: title,
                skillEmoji: emoji,
                accumulatedSeconds: 0,
                isPaused: false,
                timerResumeDate: now
            )
            let content = ActivityContent(state: state, staleDate: nil)
            
            do {
                let activity = try Activity.request(
                    attributes: attributes,
                    content: content,
                    pushType: nil
                )
                await MainActor.run {
                    LiveActivityManager.shared.activeActivities[skillKey] = activity
                    print("[LiveActivity] Started: \(activity.id)")
                }
            } catch {
                await MainActor.run {
                    print("[LiveActivity] Failed to start: \(error)")
                }
            }
        }
    }
    
    // MARK: - Update
    
    /// 更新 Live Activity 状态（暂停/恢复时调用）
    func updateActivity(skill: Hobby) {
        guard AppSettings.isLiveActivityEnabled else {
            endActivity(skill: skill)
            return
        }

        guard let activity = activeActivities[key(for: skill)] else { return }
        
        let safePaused = skill.pausedElapsed.isFinite ? max(0, skill.pausedElapsed) : 0
        let accumulated = Int(min(Double(Int.max), safePaused.rounded(.down)))
        let state = SessionActivityAttributes.ContentState(
            skillTitle: skill.title,
            skillEmoji: skill.displayEmoji,
            accumulatedSeconds: accumulated,
            isPaused: skill.isPaused,
            timerResumeDate: skill.isPaused ? nil : skill.sessionStartDate
        )
        
        let content = ActivityContent(state: state, staleDate: nil)
        
        Task {
            await activity.update(content)
            print("[LiveActivity] Updated: paused=\(skill.isPaused), accumulated=\(accumulated)")
        }
    }
    
    // MARK: - End
    
    /// 结束 Live Activity
    func endActivity(skill: Hobby) {
        guard let activity = activeActivities[key(for: skill)] else { return }
        
        let finalState = SessionActivityAttributes.ContentState(
            skillTitle: skill.title,
            skillEmoji: skill.displayEmoji,
            accumulatedSeconds: 0,
            isPaused: true,
            timerResumeDate: nil
        )
        
        let content = ActivityContent(state: finalState, staleDate: nil)
        
        Task {
            await activity.end(content, dismissalPolicy: .immediate)
            print("[LiveActivity] Ended \(skill.title)")
        }
        
        activeActivities.removeValue(forKey: key(for: skill))
    }
    
    // MARK: - Cleanup
    
    /// 清理所有残留的 Live Activities（App 启动时调用）
    func cleanupStaleActivities() {
        Task {
            for activity in Activity<SessionActivityAttributes>.activities {
                await activity.end(nil, dismissalPolicy: .immediate)
            }
        }
        activeActivities.removeAll()
    }
    
    private func key(for skill: Hobby) -> String {
        String(describing: skill.persistentModelID)
    }
}
