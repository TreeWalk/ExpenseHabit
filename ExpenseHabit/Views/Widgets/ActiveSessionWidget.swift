import SwiftUI
import SwiftData

/// 活跃计时 Widget — 显示当前正在计时的爱好
struct ActiveSessionWidget: View {
    let size: WidgetSize
    @Query(sort: \Hobby.createdAt, order: .reverse) private var hobbies: [Hobby]
    @State private var currentTime = Date()
    
    private var activeHobbies: [Hobby] {
        hobbies.filter { $0.isSessionActive }
    }
    
    private var shouldTick: Bool {
        !activeHobbies.isEmpty
    }
    
    var body: some View {
        Group {
            switch size {
            case .small:
                smallView
            case .medium, .large:
                mediumView
            }
        }
        .task(id: shouldTick) {
            await runClockIfNeeded(shouldTick)
        }
    }
    
    // MARK: - Small
    
    private var smallView: some View {
        VStack(spacing: Design.Spacing.sm) {
            ZStack {
                if !activeHobbies.isEmpty {
                    Circle()
                        .fill(Design.Colors.positive.opacity(0.15))
                        .frame(width: 36, height: 36)
                    Circle()
                        .fill(Design.Colors.positive)
                        .frame(width: 12, height: 12)
                } else {
                    Circle()
                        .fill(Design.Colors.dotInactive)
                        .frame(width: 12, height: 12)
                }
            }
            
            Text("\(activeHobbies.count)")
                .font(Design.Fonts.delta(size: 22))
                .foregroundStyle(activeHobbies.isEmpty ? Design.Colors.textTertiary : Design.Colors.positive)
            
            Text("活跃中")
                .font(Design.Fonts.label(size: 10))
                .foregroundStyle(Design.Colors.textTertiary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    // MARK: - Medium
    
    private var mediumView: some View {
        Group {
            if let hobby = activeHobbies.first {
                HStack(spacing: Design.Spacing.md) {
                    // Pulse + info
                    VStack(alignment: .leading, spacing: Design.Spacing.sm) {
                        HStack(spacing: 6) {
                            Circle()
                                .fill(Design.Colors.positive)
                                .frame(width: 8, height: 8)
                            AnimatedEmojiView(emoji: hobby.displayEmoji, size: 18,
                                              isAnimating: !hobby.isPaused)
                                .activeEmojiBreathe(!hobby.isPaused)
                            Text(hobby.title)
                                .font(Design.Fonts.cardTitle(size: 14))
                                .foregroundStyle(Design.Colors.textPrimary)
                                .lineLimit(1)
                        }
                        
                        Text(formatElapsed(hobby.sessionElapsed(at: currentTime)))
                            .font(Design.Fonts.delta(size: 20))
                            .foregroundStyle(Design.Colors.positive)
                            .monospacedDigit()
                    }
                    
                    Spacer()
                    
                    // Active count badge
                    if activeHobbies.count > 1 {
                        VStack(spacing: 2) {
                            Text("+\(activeHobbies.count - 1)")
                                .font(Design.Fonts.label(size: 12))
                                .foregroundStyle(Design.Colors.textSecondary)
                            Text("更多")
                                .font(Design.Fonts.label(size: 9))
                                .foregroundStyle(Design.Colors.textTertiary)
                        }
                    }
                }
            } else {
                HStack(spacing: Design.Spacing.md) {
                    Circle()
                        .fill(Design.Colors.dotInactive)
                        .frame(width: 10, height: 10)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("暂无活跃计时")
                            .font(Design.Fonts.label(size: 13))
                            .foregroundStyle(Design.Colors.textSecondary)
                        Text("从爱好详情页开始计时")
                            .font(Design.Fonts.label(size: 11))
                            .foregroundStyle(Design.Colors.textTertiary)
                    }
                    Spacer()
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }
    
    // MARK: - Helpers
    
    private func formatElapsed(_ seconds: TimeInterval) -> String {
        let total = Int(seconds)
        let h = total / 3600
        let m = (total % 3600) / 60
        let s = total % 60
        if h > 0 {
            return String(format: "%d:%02d:%02d", h, m, s)
        }
        return String(format: "%02d:%02d", m, s)
    }
    
    @MainActor
    private func runClockIfNeeded(_ shouldTick: Bool) async {
        guard shouldTick else { return }
        while !Task.isCancelled {
            try? await Task.sleep(for: .seconds(1))
            currentTime = Date()
        }
    }
}
