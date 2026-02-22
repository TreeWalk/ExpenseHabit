import SwiftUI
import SwiftData

/// 效率排行 Widget — CPH 最优的爱好排名
struct TopHobbyWidget: View {
    let size: WidgetSize
    @Query(sort: \Hobby.createdAt, order: .reverse) private var hobbies: [Hobby]
    
    private var sortedHobbies: [Hobby] {
        hobbies.filter { !$0.cph.isInfinite && $0.cph > 0 }
            .sorted { $0.cph < $1.cph }
    }
    
    private var displayCount: Int {
        switch size {
        case .small: return 1
        case .medium: return 3
        case .large: return 6
        }
    }
    
    var body: some View {
        switch size {
        case .small:
            smallView  // shouldn't be offered, but safe fallback
        case .medium:
            mediumView
        case .large:
            largeView
        }
    }
    
    // MARK: - Small
    
    private var smallView: some View {
        VStack(spacing: Design.Spacing.sm) {
            Text("🏆")
                .font(.system(size: 20))
            if let top = sortedHobbies.first {
                Text(top.title)
                    .font(Design.Fonts.label(size: 12))
                    .foregroundStyle(Design.Colors.textPrimary)
                    .lineLimit(1)
                Text("¥\(String(format: "%.0f", top.cph))/h")
                    .font(Design.Fonts.delta(size: 14))
                    .foregroundStyle(Design.Colors.positive)
                    .monospacedDigit()
            } else {
                Text("暂无数据")
                    .font(Design.Fonts.label(size: 11))
                    .foregroundStyle(Design.Colors.textTertiary)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    // MARK: - Medium
    
    private var mediumView: some View {
        VStack(alignment: .leading, spacing: Design.Spacing.sm) {
            HStack {
                Text("🏆")
                    .font(.system(size: 14))
                Text("效率排行")
                    .font(Design.Fonts.label(size: 12))
                    .foregroundStyle(Design.Colors.textTertiary)
                Spacer()
            }
            
            if sortedHobbies.isEmpty {
                Text("添加爱好后显示排行")
                    .font(Design.Fonts.label(size: 11))
                    .foregroundStyle(Design.Colors.textTertiary)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ForEach(Array(sortedHobbies.prefix(displayCount).enumerated()), id: \.element.id) { index, hobby in
                    HStack(spacing: Design.Spacing.sm) {
                        Text(rankIcon(index))
                            .font(.system(size: 12))
                        AnimatedEmojiView(emoji: hobby.displayEmoji, size: 16,
                                          isAnimating: hobby.isSessionActive && !hobby.isPaused)
                            .activeEmojiBreathe(hobby.isSessionActive)
                        Text(hobby.title)
                            .font(Design.Fonts.body(size: 13))
                            .foregroundStyle(Design.Colors.textPrimary)
                            .lineLimit(1)
                        Spacer()
                        Text("¥\(String(format: "%.0f", hobby.cph))/h")
                            .font(Design.Fonts.label(size: 12))
                            .foregroundStyle(Design.Colors.textSecondary)
                            .monospacedDigit()
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
    
    // MARK: - Large
    
    private var largeView: some View {
        VStack(alignment: .leading, spacing: Design.Spacing.sm) {
            HStack {
                Text("🏆")
                    .font(.system(size: 16))
                Text("效率排行")
                    .font(Design.Fonts.cardTitle(size: 14))
                    .foregroundStyle(Design.Colors.textPrimary)
                Spacer()
                Text("\(sortedHobbies.count) 个")
                    .font(Design.Fonts.label(size: 11))
                    .foregroundStyle(Design.Colors.textTertiary)
            }
            
            if sortedHobbies.isEmpty {
                VStack(spacing: Design.Spacing.sm) {
                    Text("🏆")
                        .font(.system(size: 32))
                    Text("添加爱好后显示排行")
                        .font(Design.Fonts.body())
                        .foregroundStyle(Design.Colors.textTertiary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ForEach(Array(sortedHobbies.prefix(displayCount).enumerated()), id: \.element.id) { index, hobby in
                    HStack(spacing: Design.Spacing.sm) {
                        Text(rankIcon(index))
                            .font(.system(size: 14))
                            .frame(width: 22)
                        
                        VStack(alignment: .leading, spacing: 1) {
                            HStack(spacing: 4) {
                                AnimatedEmojiView(emoji: hobby.displayEmoji, size: 16,
                                                  isAnimating: hobby.isSessionActive && !hobby.isPaused)
                                    .activeEmojiBreathe(hobby.isSessionActive)
                                Text(hobby.title)
                                    .font(Design.Fonts.body(size: 13))
                                    .foregroundStyle(Design.Colors.textPrimary)
                                    .lineLimit(1)
                            }
                            Text("\(String(format: "%.1f", hobby.totalHours))h · \(hobby.achievementTier.icon)\(hobby.achievementTier.localizedName)")
                                .font(Design.Fonts.label(size: 10))
                                .foregroundStyle(Design.Colors.textTertiary)
                        }
                        
                        Spacer()
                        
                        Text("¥\(String(format: "%.0f", hobby.cph))/h")
                            .font(Design.Fonts.delta(size: 14))
                            .foregroundStyle(index == 0 ? Design.Colors.positive : Design.Colors.textSecondary)
                            .monospacedDigit()
                    }
                    .padding(.vertical, 2)
                    
                    if index < min(sortedHobbies.count, displayCount) - 1 {
                        Divider()
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
    
    // MARK: - Helpers
    
    private func rankIcon(_ index: Int) -> String {
        switch index {
        case 0: return "🥇"
        case 1: return "🥈"
        case 2: return "🥉"
        default: return "\(index + 1)."
        }
    }
}
