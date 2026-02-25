import SwiftUI
import SwiftData

/// 效率排行 Widget — CPH 最优的技能排名
struct TopSkillWidget: View {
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
            Image(systemName: "trophy")
                .font(.system(size: 18, weight: .light))
                .foregroundStyle(Design.Colors.textTertiary.opacity(0.5))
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
                Image(systemName: "trophy")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(Design.Colors.textTertiary)
                Text("效率排行")
                    .font(Design.Fonts.label(size: 12))
                    .foregroundStyle(Design.Colors.textTertiary)
                Spacer()
            }
            
            if sortedHobbies.isEmpty {
                Text("添加技能后显示排行")
                    .font(Design.Fonts.label(size: 11))
                    .foregroundStyle(Design.Colors.textTertiary)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ForEach(Array(sortedHobbies.prefix(displayCount).enumerated()), id: \.element.id) { index, skill in
                    HStack(spacing: Design.Spacing.sm) {
                        Text(rankLabel(index))
                            .font(Design.Fonts.label(size: 12))
                            .foregroundStyle(index == 0 ? Design.Colors.accent : Design.Colors.textTertiary)
                        AnimatedEmojiView(emoji: skill.displayEmoji, size: 16,
                                          isAnimating: skill.isSessionActive && !skill.isPaused)
                            .activeEmojiBreathe(skill.isSessionActive)
                        Text(skill.title)
                            .font(Design.Fonts.body(size: 13))
                            .foregroundStyle(Design.Colors.textPrimary)
                            .lineLimit(1)
                        Spacer()
                        Text("¥\(String(format: "%.0f", skill.cph))/h")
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
                Image(systemName: "trophy")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(Design.Colors.textTertiary)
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
                    Image(systemName: "trophy")
                        .font(.system(size: 28, weight: .light))
                        .foregroundStyle(Design.Colors.textTertiary.opacity(0.5))
                    Text("添加技能后显示排行")
                        .font(Design.Fonts.body())
                        .foregroundStyle(Design.Colors.textTertiary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ForEach(Array(sortedHobbies.prefix(displayCount).enumerated()), id: \.element.id) { index, skill in
                    HStack(spacing: Design.Spacing.sm) {
                        Text(rankLabel(index))
                            .font(Design.Fonts.label(size: 13))
                            .foregroundStyle(index == 0 ? Design.Colors.accent : Design.Colors.textTertiary)
                            .frame(width: 22)
                        
                        VStack(alignment: .leading, spacing: 1) {
                            HStack(spacing: 4) {
                                AnimatedEmojiView(emoji: skill.displayEmoji, size: 16,
                                                  isAnimating: skill.isSessionActive && !skill.isPaused)
                                    .activeEmojiBreathe(skill.isSessionActive)
                                Text(skill.title)
                                    .font(Design.Fonts.body(size: 13))
                                    .foregroundStyle(Design.Colors.textPrimary)
                                    .lineLimit(1)
                            }
                            HStack(spacing: 3) {
                                Image(systemName: skill.achievementTier.systemIcon)
                                    .font(.system(size: 9, weight: .medium))
                                    .foregroundStyle(Design.Colors.textTertiary)
                                Text("\(String(format: "%.1f", skill.totalHours))h · \(skill.achievementTier.localizedName)")
                            }
                                .font(Design.Fonts.label(size: 10))
                                .foregroundStyle(Design.Colors.textTertiary)
                        }
                        
                        Spacer()
                        
                        Text("¥\(String(format: "%.0f", skill.cph))/h")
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
    
    private func rankLabel(_ index: Int) -> String {
        switch index {
        case 0: return "1st"
        case 1: return "2nd"
        case 2: return "3rd"
        default: return "\(index + 1)th"
        }
    }
}
