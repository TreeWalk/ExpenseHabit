import ActivityKit
import Foundation
import SwiftData

enum AppSettings {
    static let liveActivityEnabledKey = "liveActivityEnabled"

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
    private var activeActivities: [PersistentIdentifier: Activity<SessionActivityAttributes>] = [:]
    
    private init() {}
    
    // MARK: - Start
    
    /// 开始计时 Live Activity
    func startActivity(hobby: Hobby) {
        guard AppSettings.isLiveActivityEnabled else {
            print("[LiveActivity] Disabled by settings")
            return
        }

        guard ActivityAuthorizationInfo().areActivitiesEnabled else {
            print("[LiveActivity] Activities not enabled")
            return
        }
        
        let hobbyKey = key(for: hobby)
        
        // End existing activity for the same hobby if any
        if let existing = activeActivities[hobbyKey] {
            Task { await existing.end(nil, dismissalPolicy: .immediate) }
        }
        
        let attributes = SessionActivityAttributes(
            startTime: Date()
        )
        
        let state = SessionActivityAttributes.ContentState(
            hobbyTitle: hobby.title,
            hobbyEmoji: hobby.displayEmoji,
            accumulatedSeconds: 0,
            isPaused: false,
            timerResumeDate: Date()
        )
        
        let content = ActivityContent(state: state, staleDate: nil)
        
        do {
            let activity = try Activity.request(
                attributes: attributes,
                content: content,
                pushType: nil
            )
            activeActivities[hobbyKey] = activity
            print("[LiveActivity] Started: \(activity.id)")
        } catch {
            print("[LiveActivity] Failed to start: \(error)")
        }
    }
    
    // MARK: - Update
    
    /// 更新 Live Activity 状态（暂停/恢复时调用）
    func updateActivity(hobby: Hobby) {
        guard AppSettings.isLiveActivityEnabled else {
            endActivity(hobby: hobby)
            return
        }

        guard let activity = activeActivities[key(for: hobby)] else { return }
        
        let accumulated = Int(hobby.pausedElapsed)
        let state = SessionActivityAttributes.ContentState(
            hobbyTitle: hobby.title,
            hobbyEmoji: hobby.displayEmoji,
            accumulatedSeconds: accumulated,
            isPaused: hobby.isPaused,
            timerResumeDate: hobby.isPaused ? nil : hobby.sessionStartDate
        )
        
        let content = ActivityContent(state: state, staleDate: nil)
        
        Task {
            await activity.update(content)
            print("[LiveActivity] Updated: paused=\(hobby.isPaused), accumulated=\(accumulated)")
        }
    }
    
    // MARK: - End
    
    /// 结束 Live Activity
    func endActivity(hobby: Hobby) {
        guard let activity = activeActivities[key(for: hobby)] else { return }
        
        let finalState = SessionActivityAttributes.ContentState(
            hobbyTitle: hobby.title,
            hobbyEmoji: hobby.displayEmoji,
            accumulatedSeconds: 0,
            isPaused: true,
            timerResumeDate: nil
        )
        
        let content = ActivityContent(state: finalState, staleDate: nil)
        
        Task {
            await activity.end(content, dismissalPolicy: .immediate)
            print("[LiveActivity] Ended \(hobby.title)")
        }
        
        activeActivities.removeValue(forKey: key(for: hobby))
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
    
    private func key(for hobby: Hobby) -> PersistentIdentifier {
        hobby.persistentModelID
    }
}
