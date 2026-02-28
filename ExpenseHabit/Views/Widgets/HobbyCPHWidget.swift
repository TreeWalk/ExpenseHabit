import SwiftUI
import SwiftData

/// 技能 CPH Widget — 显示单个技能的实时 CPH
struct SkillCPHWidget: View {
    let size: WidgetSize
    let boundSkillTitle: String?
    
    @Query(sort: \Hobby.createdAt, order: .reverse) private var hobbies: [Hobby]
    @State private var currentTime = Date()
    
    private var skill: Hobby? {
        if let title = boundSkillTitle {
            return hobbies.first(where: { $0.title == title })
        }
        return hobbies.first
    }
    
    private var shouldTick: Bool {
        skill?.isSessionActive == true
    }
    
    var body: some View {
        Group {
            if let skill = skill {
                switch size {
                case .small:
                    smallView(skill)
                case .medium:
                    mediumView(skill)
                case .large:
                    mediumView(skill) // fallback to medium
                }
            } else {
                emptyView
            }
        }
        .task(id: shouldTick) {
            await runClockIfNeeded(shouldTick)
        }
    }
    
    // MARK: - Small
    
    private func smallView(_ skill: Hobby) -> some View {
        VStack(spacing: Design.Spacing.sm) {
            HStack(spacing: 4) {
                AnimatedEmojiView(emoji: skill.displayEmoji, size: 18,
                                  isAnimating: skill.isSessionActive && !skill.isPaused)
                    .activeEmojiBreathe(skill.isSessionActive)
                Text(skill.title)
                    .font(Design.Fonts.label(size: 12))
                    .foregroundStyle(Design.Colors.textSecondary)
                    .lineLimit(1)
                if skill.isSessionActive {
                    Circle()
                        .fill(Design.Colors.positive)
                        .frame(width: 6, height: 6)
                }
            }
            
            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Text("¥")
                    .font(Design.Fonts.label(size: 12))
                    .foregroundStyle(Design.Colors.textSecondary)
                Text(cphString(skill))
                    .font(Design.Fonts.delta(size: 24))
                    .fontWeight(.bold)
                    .foregroundStyle(Design.Colors.textPrimary)
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                Text("/h")
                    .font(Design.Fonts.label(size: 11))
                    .foregroundStyle(Design.Colors.textTertiary)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    // MARK: - Medium
    
    private func mediumView(_ skill: Hobby) -> some View {
        HStack(spacing: Design.Spacing.md) {
            VStack(alignment: .leading, spacing: Design.Spacing.sm) {
                HStack(spacing: 4) {
                    AnimatedEmojiView(emoji: skill.displayEmoji, size: 22,
                                      isAnimating: skill.isSessionActive && !skill.isPaused)
                        .activeEmojiBreathe(skill.isSessionActive)
                    Text(skill.title)
                        .font(Design.Fonts.cardTitle(size: 15))
                        .foregroundStyle(Design.Colors.textPrimary)
                        .lineLimit(1)
                    if skill.isSessionActive {
                        Circle()
                            .fill(Design.Colors.positive)
                            .frame(width: 8, height: 8)
                    }
                }
                
                HStack(alignment: .firstTextBaseline, spacing: 2) {
                    Text("¥")
                        .font(Design.Fonts.label(size: 14))
                        .foregroundStyle(Design.Colors.textSecondary)
                    Text(cphString(skill))
                        .font(Design.Fonts.delta(size: 26))
                        .fontWeight(.bold)
                        .foregroundStyle(Design.Colors.textPrimary)
                        .monospacedDigit()
                    Text("/h")
                        .font(Design.Fonts.label(size: 12))
                        .foregroundStyle(Design.Colors.textTertiary)
                }
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: Design.Spacing.xs) {
                WeightIndicator(valueIndex: skill.valueIndex, dotSize: 4)
                
                Text("激情 \(skill.valueIndex)/10")
                    .font(Design.Fonts.label(size: 10))
                    .foregroundStyle(Design.Colors.textTertiary)
                
                HStack(spacing: 4) {
                    Image(systemName: skill.achievementTier.systemIcon)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(Design.Colors.textTertiary)
                    Text(skill.achievementTier.localizedName)
                        .font(Design.Fonts.label(size: 10))
                        .foregroundStyle(Design.Colors.textSecondary)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }
    
    // MARK: - Empty
    
    private var emptyView: some View {
        VStack(spacing: Design.Spacing.sm) {
            Image(systemName: "yensign.circle")
                .font(.system(size: 24, weight: .light))
                .foregroundStyle(Design.Colors.textTertiary.opacity(0.5))
            Text("添加技能后显示")
                .font(Design.Fonts.label(size: 11))
                .foregroundStyle(Design.Colors.textTertiary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    // MARK: - Helpers
    
    private func cphString(_ skill: Hobby) -> String {
        let cph = skill.realtimeCPH(at: currentTime)
        return cph.isInfinite ? "—" : String(format: "%.1f", cph)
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
