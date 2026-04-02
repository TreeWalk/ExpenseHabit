import SwiftUI
import SwiftData

/// 技能详情 Widget — 展示单个技能的完整信息卡片
struct SkillDetailWidget: View {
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
                    largeView(skill)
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
            // Title + active indicator
            HStack(spacing: 4) {
                if skill.isSessionActive {
                    Circle()
                        .fill(Design.Colors.positive)
                        .frame(width: 6, height: 6)
                }
                AnimatedEmojiView(emoji: skill.displayEmoji, size: 24,
                                  isAnimating: skill.isSessionActive && !skill.isPaused)
                Text(skill.title)
                    .font(Design.Fonts.cardTitle(size: 13))
                    .foregroundStyle(Design.Colors.textPrimary)
                    .lineLimit(1)
            }
            
            // CPH big number
            HStack(alignment: .firstTextBaseline, spacing: 1) {
                Text("¥")
                    .font(Design.Fonts.label(size: 10))
                    .foregroundStyle(Design.Colors.textSecondary)
                Text(cphString(skill))
                    .font(Design.Fonts.delta(size: 20))
                    .fontWeight(.bold)
                    .foregroundStyle(Design.Colors.textPrimary)
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                Text("/h")
                    .font(Design.Fonts.label(size: 9))
                    .foregroundStyle(Design.Colors.textTertiary)
            }
            
            // Tier badge
            HStack(spacing: 3) {
                Image(systemName: skill.achievementTier.systemIcon)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(Design.Colors.textTertiary)
                Text(skill.achievementTier.localizedName)
                    .font(Design.Fonts.label(size: 9))
                    .foregroundStyle(Design.Colors.textTertiary)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    // MARK: - Medium
    
    private func mediumView(_ skill: Hobby) -> some View {
        VStack(alignment: .leading, spacing: Design.Spacing.md) {
            // Header
            HStack(alignment: .top, spacing: Design.Spacing.md) {
                HStack(alignment: .top, spacing: 8) {
                    AnimatedEmojiView(emoji: skill.displayEmoji, size: 22,
                                      isAnimating: skill.isSessionActive && !skill.isPaused)
                        .frame(width: 24, alignment: .leading)
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text(skill.title)
                            .font(Design.Fonts.cardTitle(size: 15))
                            .foregroundStyle(Design.Colors.textPrimary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.85)
                        
                        HStack(spacing: 4) {
                            Image(systemName: skill.achievementTier.systemIcon)
                                .font(.system(size: 12, weight: .medium))
                                .foregroundStyle(Design.Colors.textTertiary)
                            Text(skill.achievementTier.localizedName)
                                .font(Design.Fonts.label(size: 11))
                                .foregroundStyle(Design.Colors.textTertiary)
                            if skill.isSessionActive {
                                HStack(spacing: 3) {
                                    Circle()
                                        .fill(Design.Colors.positive)
                                        .frame(width: 5, height: 5)
                                    Text("计时中")
                                        .font(Design.Fonts.label(size: 9))
                                        .foregroundStyle(Design.Colors.positive)
                                }
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Design.Colors.positive.opacity(0.1))
                                .clipShape(Capsule())
                            }
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .layoutPriority(1)
                
                // CPH
                VStack(alignment: .trailing, spacing: 1) {
                    HStack(alignment: .firstTextBaseline, spacing: 2) {
                        Text("¥")
                            .font(Design.Fonts.label(size: 12))
                            .foregroundStyle(Design.Colors.textSecondary)
                        Text(cphString(skill))
                            .font(Design.Fonts.delta(size: 22))
                            .fontWeight(.bold)
                            .foregroundStyle(Design.Colors.textPrimary)
                            .monospacedDigit()
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                        Text("/h")
                            .font(Design.Fonts.label(size: 10))
                            .foregroundStyle(Design.Colors.textTertiary)
                    }
                }
                .frame(minWidth: 104, alignment: .trailing)
            }
            
            // Stats row
            HStack(spacing: 0) {
                statCell(label: AppLocale.text(zhHans: "投资", en: "Spent"), value: "¥\(String(format: "%.0f", skill.totalCost))")
                Divider()
                    .frame(height: 28)
                statCell(label: AppLocale.text(zhHans: "时长", en: "Hours"), value: "\(String(format: "%.1f", skill.totalHours))h")
                Divider()
                    .frame(height: 28)
                statCell(label: AppLocale.text(zhHans: "激情", en: "Enjoyment"), value: "\(skill.valueIndex)/10")
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
    
    // MARK: - Large
    
    private func largeView(_ skill: Hobby) -> some View {
        VStack(alignment: .leading, spacing: Design.Spacing.md) {
            // Header
            HStack(spacing: Design.Spacing.sm) {
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        AnimatedEmojiView(emoji: skill.displayEmoji, size: 26,
                                          isAnimating: skill.isSessionActive && !skill.isPaused)
                        Text(skill.title)
                            .font(Design.Fonts.cardTitle(size: 17))
                            .foregroundStyle(Design.Colors.textPrimary)
                        if skill.isSessionActive {
                            HStack(spacing: 3) {
                                Circle()
                                    .fill(Design.Colors.positive)
                                    .frame(width: 7, height: 7)
                                Text("计时中")
                                    .font(Design.Fonts.label(size: 10))
                                    .foregroundStyle(Design.Colors.positive)
                            }
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Design.Colors.positive.opacity(0.1))
                            .clipShape(Capsule())
                        }
                    }
                    HStack(spacing: 3) {
                        Image(systemName: skill.achievementTier.systemIcon)
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(Design.Colors.textTertiary)
                        Text(skill.achievementTier.localizedName)
                            .font(Design.Fonts.label(size: 12))
                            .foregroundStyle(Design.Colors.textTertiary)
                        Text("·")
                            .foregroundStyle(Design.Colors.textTertiary)
                        Text(skill.achievementTier.hours)
                            .font(Design.Fonts.label(size: 11))
                            .foregroundStyle(Design.Colors.textTertiary)
                    }
                }
                
                Spacer()
            }
            
            // CPH hero
            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Text("¥")
                    .font(Design.Fonts.label(size: 16))
                    .foregroundStyle(Design.Colors.textSecondary)
                Text(cphString(skill))
                    .font(Design.Fonts.zenNumber(size: 38))
                    .fontWeight(.bold)
                    .foregroundStyle(Design.Colors.textPrimary)
                    .monospacedDigit()
                Text("/h")
                    .font(Design.Fonts.label(size: 14))
                    .foregroundStyle(Design.Colors.textTertiary)
            }
            
            // Weight indicator
            WeightIndicator(valueIndex: skill.valueIndex, dotSize: 5)
            
            Divider()
            
            // Stats grid
            HStack(spacing: 0) {
                statCell(label: AppLocale.text(zhHans: "总费用", en: "Total cost"), value: "¥\(String(format: "%.0f", skill.totalCost))")
                Divider().frame(height: 24).opacity(0.6)
                statCell(label: AppLocale.text(zhHans: "总时长", en: "Total hours"), value: "\(String(format: "%.1f", skill.totalHours))h")
                Divider().frame(height: 24).opacity(0.6)
                statCell(label: AppLocale.text(zhHans: "装备", en: "Gear"), value: AppLocale.text(zhHans: "\(skill.hardAssets.count)件", en: "\(skill.hardAssets.count)"))
                Divider().frame(height: 24).opacity(0.6)
                statCell(label: AppLocale.text(zhHans: "记录", en: "Records"), value: AppLocale.text(zhHans: "\(skill.softAssets.count)次", en: "\(skill.softAssets.count)"))
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
    
    // MARK: - Empty
    
    private var emptyView: some View {
        VStack(spacing: Design.Spacing.sm) {
            Image(systemName: "square.dashed")
                .font(.system(size: 28))
                .foregroundStyle(Design.Colors.textTertiary.opacity(0.5))
            Text("请选择一个技能")
                .font(Design.Fonts.label(size: 12))
                .foregroundStyle(Design.Colors.textTertiary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    // MARK: - Helpers
    
    private func statCell(label: String, value: String) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(Design.Fonts.delta(size: 14))
                .foregroundStyle(Design.Colors.textPrimary)
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            Text(label)
                .font(Design.Fonts.label(size: 10))
                .foregroundStyle(Design.Colors.textTertiary)
        }
        .frame(maxWidth: .infinity)
    }
    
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
