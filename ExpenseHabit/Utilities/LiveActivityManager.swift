import ActivityKit
import Foundation

/// 管理 Live Activity 的创建、更新和结束
/// 封装 ActivityKit API，供 SessionView 调用
@MainActor
final class LiveActivityManager {
    static let shared = LiveActivityManager()
    
    private var currentActivity: Activity<SessionActivityAttributes>?
    
    private init() {}
    
    // MARK: - Start
    
    /// 开始计时 Live Activity
    func startActivity(hobby: Hobby) {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else {
            print("[LiveActivity] Activities not enabled")
            return
        }
        
        // End any existing activity first
        endActivity()
        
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
            currentActivity = try Activity.request(
                attributes: attributes,
                content: content,
                pushType: nil
            )
            print("[LiveActivity] Started: \(currentActivity?.id ?? "nil")")
        } catch {
            print("[LiveActivity] Failed to start: \(error)")
        }
    }
    
    // MARK: - Update
    
    /// 更新 Live Activity 状态（暂停/恢复时调用）
    func updateActivity(hobby: Hobby) {
        guard let activity = currentActivity else { return }
        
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
    func endActivity() {
        guard let activity = currentActivity else { return }
        
        let finalState = SessionActivityAttributes.ContentState(
            accumulatedSeconds: 0,
            isPaused: true,
            timerResumeDate: nil
        )
        
        let content = ActivityContent(state: finalState, staleDate: nil)
        
        Task {
            await activity.end(content, dismissalPolicy: .immediate)
            print("[LiveActivity] Ended")
        }
        
        currentActivity = nil
    }
    
    // MARK: - Cleanup
    
    /// 清理所有残留的 Live Activities（App 启动时调用）
    func cleanupStaleActivities() {
        Task {
            for activity in Activity<SessionActivityAttributes>.activities {
                await activity.end(nil, dismissalPolicy: .immediate)
            }
        }
    }
}
