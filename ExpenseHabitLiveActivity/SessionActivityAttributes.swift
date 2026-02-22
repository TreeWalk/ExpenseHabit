import ActivityKit
import Foundation

/// Live Activity 数据模型 — 定义灵动岛/锁屏计时器的静态与动态属性
struct SessionActivityAttributes: ActivityAttributes {
    /// 静态属性 — 活动创建时确定，不可变
    let startTime: Date
    
    /// 动态状态 — 可随时更新
    struct ContentState: Codable, Hashable {
        /// 爱好名称（可在编辑后实时同步）
        let hobbyTitle: String
        /// 爱好图标（可在编辑后实时同步）
        let hobbyEmoji: String
        /// 暂停前累计的秒数
        let accumulatedSeconds: Int
        /// 是否暂停
        let isPaused: Bool
        /// 用于实时计时的基准时间（非暂停时为恢复/开始时间，暂停时为 nil）
        /// Live Activity 使用 Text(.timer) 基于此做本地倒计时
        let timerResumeDate: Date?
    }
}
