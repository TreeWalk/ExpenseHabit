import ActivityKit
import Foundation

/// 管理 Live Activity 的创建、更新和结束
/// 封装 ActivityKit API，供 SessionView 调用
@MainActor
final class LiveActivityManager {
    static let shared = LiveActivityManager()
    
    // Store multiple activities by hobby title
    private var activeActivities: [String: Activity<SessionActivityAttributes>] = [:]
    
    private init() {}
    
    // MARK: - Start
    
    /// 开始计时 Live Activity
    func startActivity(hobby: Hobby) {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else {
            print("[LiveActivity] Activities not enabled")
            return
        }
        
        // End existing activity for the same hobby if any
        if let existing = activeActivities[hobby.title] {
            Task { await existing.end(nil, dismissalPolicy: .immediate) }
        }
        
        let attributes = SessionActivityAttributes(
            hobbyTitle: hobby.title,
            hobbyEmoji: hobby.displayEmoji,
            startTime: Date()
        )
        
        let state = SessionActivityAttributes.ContentState(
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
            activeActivities[hobby.title] = activity
            print("[LiveActivity] Started: \(activity.id)")
        } catch {
            print("[LiveActivity] Failed to start: \(error)")
        }
    }
    
    // MARK: - Update
    
    /// 更新 Live Activity 状态（暂停/恢复时调用）
    func updateActivity(hobby: Hobby) {
        guard let activity = activeActivities[hobby.title] else { return }
        
        let accumulated = Int(hobby.pausedElapsed)
        let state = SessionActivityAttributes.ContentState(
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
        guard let activity = activeActivities[hobby.title] else { return }
        
        let finalState = SessionActivityAttributes.ContentState(
            accumulatedSeconds: 0,
            isPaused: true,
            timerResumeDate: nil
        )
        
        let content = ActivityContent(state: finalState, staleDate: nil)
        
        Task {
            await activity.end(content, dismissalPolicy: .immediate)
            print("[LiveActivity] Ended \(hobby.title)")
        }
        
        activeActivities.removeValue(forKey: hobby.title)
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
}
