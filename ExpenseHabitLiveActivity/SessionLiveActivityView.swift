import ActivityKit
import WidgetKit
import SwiftUI
import AppIntents

/// Live Activity 计时组件 — 灵动岛 + 锁屏横幅
struct SessionLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: SessionActivityAttributes.self) { context in
            // ===== 锁屏横幅 (Lock Screen Banner) =====
            LockScreenBannerView(context: context)
        } dynamicIsland: { context in
            DynamicIsland {
                // ===== 展开视图 (Expanded) — 长按灵动岛 =====
                DynamicIslandExpandedRegion(.leading) {
                    if context.state.isPaused {
                        HStack(spacing: 6) {
                            Image(systemName: "pause.fill")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundStyle(Color.orange)
                            Text("已暂停")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundStyle(.white)
                        }
                    } else {
                        HStack(spacing: 6) {
                            Image(systemName: "record.circle")
                                .font(.system(size: 10))
                                .foregroundStyle(Color.green)
                                .symbolEffect(.pulse)
                            Text("计时中")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundStyle(.white)
                        }
                    }
                }
                
                DynamicIslandExpandedRegion(.trailing) {
                    Text(context.attributes.hobbyEmoji)
                        .font(.system(size: 32))
                }
                
                DynamicIslandExpandedRegion(.center) {
                    Text(context.attributes.hobbyTitle)
                        .font(.system(size: 20, weight: .semibold, design: .rounded))
                        .foregroundStyle(Color.orange)
                }
                
                DynamicIslandExpandedRegion(.bottom) {
                    VStack(spacing: 16) {
                        HStack(alignment: .bottom) {
                            // 大字计时
                            elapsedText(context: context, style: .expanded)
                            
                            Spacer()
                            
                            // 开始时间
                            VStack(alignment: .trailing, spacing: 2) {
                                Text("开始于")
                                    .font(.system(size: 12, weight: .medium))
                                    .foregroundStyle(.gray)
                                Text(context.attributes.startTime, style: .time)
                                    .font(.system(size: 16, weight: .semibold, design: .monospaced))
                                    .foregroundStyle(Color.orange)
                            }
                        }
                    }
                    .padding(.top, 4)
                    .padding(.bottom, 6)
                }
                
            } compactLeading: {
                // ===== 紧凑视图 Leading — 计时 =====
                elapsedText(context: context, style: .compact)
                    .padding(.leading, 4)
            } compactTrailing: {
                // ===== 紧凑视图 Trailing — Emoji =====
                Text(context.attributes.hobbyEmoji)
                    .font(.system(size: 14))
                    .padding(.trailing, 4)
            } minimal: {
                // ===== 最小视图 =====
                Text(context.attributes.hobbyEmoji)
                    .font(.system(size: 14))
            }
        }
    }
    
    // MARK: - Elapsed Time Display
    
    enum TimerStyle {
        case compact, expanded, lockScreen
    }
    
    @ViewBuilder
    func elapsedText(context: ActivityViewContext<SessionActivityAttributes>, style: TimerStyle) -> some View {
        if context.state.isPaused {
            // 暂停时：显示静态累计时间
            let accumulated = context.state.accumulatedSeconds
            let text = formatChineseElapsed(seconds: accumulated)
            
            switch style {
            case .compact:
                Text(formatCompactElapsed(seconds: accumulated))
                    .font(.system(size: 12, weight: .semibold, design: .monospaced))
                    .foregroundStyle(.white)
            case .expanded:
                Text(text)
                    .font(.system(size: 28, weight: .bold))
                    .foregroundStyle(.white)
            case .lockScreen:
                Text(text)
                    .font(.system(size: 24, weight: .bold))
                    .foregroundStyle(.white)
            }
        } else if let resumeDate = context.state.timerResumeDate {
            // 运行中：使用 Text(.timer) 实时更新
            let baseInterval = TimeInterval(context.state.accumulatedSeconds)
            let adjustedDate = resumeDate.addingTimeInterval(-baseInterval)
            
            switch style {
            case .compact:
                Text(adjustedDate, style: .timer)
                    .font(.system(size: 12, weight: .semibold, design: .monospaced))
                    .foregroundStyle(.white)
                    .monospacedDigit()
                    .multilineTextAlignment(.center)
            case .expanded:
                Text(adjustedDate, style: .timer)
                    .font(.system(size: 28, weight: .bold))
                    .foregroundStyle(.white)
                    .monospacedDigit()
            case .lockScreen:
                Text(adjustedDate, style: .timer)
                    .font(.system(size: 24, weight: .bold))
                    .foregroundStyle(.white)
                    .monospacedDigit()
            }
        }
    }
    
    // MARK: - Format Helpers
    
    /// 中文格式：1分钟10秒
    func formatChineseElapsed(seconds: Int) -> String {
        let h = seconds / 3600
        let m = (seconds % 3600) / 60
        let s = seconds % 60
        
        if h > 0 {
            return "\(h)小时\(m)分钟\(s)秒"
        } else if m > 0 {
            return "\(m)分钟\(s)秒"
        } else {
            return "\(s)秒"
        }
    }
    
    /// 紧凑格式：0:05
    func formatCompactElapsed(seconds: Int) -> String {
        let m = seconds / 60
        let s = seconds % 60
        return "\(m):\(String(format: "%02d", s))"
    }
}

// MARK: - Lock Screen Banner View

struct LockScreenBannerView: View {
    let context: ActivityViewContext<SessionActivityAttributes>
    
    var body: some View {
        HStack(spacing: 12) {
            // Left: Timer info
            VStack(alignment: .leading, spacing: 6) {
                // Status row
                HStack(spacing: 6) {
                    if context.state.isPaused {
                        Image(systemName: "pause.fill")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(Color.orange)
                        Text("已暂停")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(.white)
                    } else {
                        Image(systemName: "record.circle")
                            .font(.system(size: 10))
                            .foregroundStyle(Color.green)
                        Text("计时中")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(.white)
                    }
                }
                
                // Hobby title
                Text(context.attributes.hobbyTitle)
                    .font(.system(size: 18, weight: .semibold, design: .rounded))
                    .foregroundStyle(Color.orange)
                
                // Elapsed time
                lockScreenElapsedText
            }
            
            Spacer()
            
            // Right: Emoji + Start time
            VStack(alignment: .trailing, spacing: 6) {
                Text(context.attributes.hobbyEmoji)
                    .font(.system(size: 28))
                
                VStack(alignment: .trailing, spacing: 2) {
                    Text("开始于")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(.gray)
                    Text(context.attributes.startTime, style: .time)
                        .font(.system(size: 14, weight: .semibold, design: .monospaced))
                        .foregroundStyle(Color.orange)
                }
            }
        }
        .padding(16)
        .background(Color.black)
    }
    
    @ViewBuilder
    var lockScreenElapsedText: some View {
        if context.state.isPaused {
            let accumulated = context.state.accumulatedSeconds
            let h = accumulated / 3600
            let m = (accumulated % 3600) / 60
            let s = accumulated % 60
            
            if h > 0 {
                Text("\(h)小时\(m)分钟\(s)秒")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(.white)
            } else if m > 0 {
                Text("\(m)分钟\(s)秒")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(.white)
            } else {
                Text("\(s)秒")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(.white)
            }
        } else if let resumeDate = context.state.timerResumeDate {
            let baseInterval = TimeInterval(context.state.accumulatedSeconds)
            let adjustedDate = resumeDate.addingTimeInterval(-baseInterval)
            
            Text(adjustedDate, style: .timer)
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(.white)
                .monospacedDigit()
        }
    }
}
