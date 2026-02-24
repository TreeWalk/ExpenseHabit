import SwiftUI
import SwiftData

/// 爱好详情 Widget — 展示单个爱好的完整信息卡片
struct HobbyDetailWidget: View {
    let size: WidgetSize
    let boundHobbyTitle: String?
    
    @Query(sort: \Hobby.createdAt, order: .reverse) private var hobbies: [Hobby]
    @State private var currentTime = Date()
    
    private var hobby: Hobby? {
        if let title = boundHobbyTitle {
            return hobbies.first(where: { $0.title == title })
        }
        return hobbies.first
    }
    
    private var shouldTick: Bool {
        hobby?.isSessionActive == true
    }
    
    var body: some View {
        Group {
            if let hobby = hobby {
                switch size {
                case .small:
                    smallView(hobby)
                case .medium:
                    mediumView(hobby)
                case .large:
                    largeView(hobby)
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
    
    private func smallView(_ hobby: Hobby) -> some View {
        VStack(spacing: Design.Spacing.sm) {
            // Title + active indicator
            HStack(spacing: 4) {
                if hobby.isSessionActive {
                    Circle()
                        .fill(Design.Colors.positive)
                        .frame(width: 6, height: 6)
                }
                AnimatedEmojiView(emoji: hobby.displayEmoji, size: 24,
                                  isAnimating: hobby.isSessionActive && !hobby.isPaused)
                Text(hobby.title)
                    .font(Design.Fonts.cardTitle(size: 13))
                    .foregroundStyle(Design.Colors.textPrimary)
                    .lineLimit(1)
            }
            
            // CPH big number
            HStack(alignment: .firstTextBaseline, spacing: 1) {
                Text("¥")
                    .font(Design.Fonts.label(size: 10))
                    .foregroundStyle(Design.Colors.textSecondary)
                Text(cphString(hobby))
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
            HStack(spacing: 2) {
                AnimatedEmojiView(emoji: hobby.achievementTier.icon, size: 14, isAnimating: false)
                Text(hobby.achievementTier.localizedName)
                    .font(Design.Fonts.label(size: 9))
                    .foregroundStyle(Design.Colors.textTertiary)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    // MARK: - Medium
    
    private func mediumView(_ hobby: Hobby) -> some View {
        VStack(alignment: .leading, spacing: Design.Spacing.md) {
            // Header
            HStack(alignment: .top, spacing: Design.Spacing.md) {
                HStack(alignment: .top, spacing: 8) {
                    AnimatedEmojiView(emoji: hobby.displayEmoji, size: 22,
                                      isAnimating: hobby.isSessionActive && !hobby.isPaused)
                        .frame(width: 24, alignment: .leading)
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text(hobby.title)
                            .font(Design.Fonts.cardTitle(size: 15))
                            .foregroundStyle(Design.Colors.textPrimary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.85)
                        
                        HStack(spacing: 4) {
                            AnimatedEmojiView(emoji: hobby.achievementTier.icon, size: 15, isAnimating: false)
                            Text(hobby.achievementTier.localizedName)
                                .font(Design.Fonts.label(size: 11))
                                .foregroundStyle(Design.Colors.textTertiary)
                            if hobby.isSessionActive {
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
                        Text(cphString(hobby))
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
                statCell(label: "投资", value: "¥\(String(format: "%.0f", hobby.totalCost))")
                Divider()
                    .frame(height: 28)
                statCell(label: "时长", value: "\(String(format: "%.1f", hobby.totalHours))h")
                Divider()
                    .frame(height: 28)
                statCell(label: "爽感", value: "\(hobby.valueIndex)/10")
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
    
    // MARK: - Large
    
    private func largeView(_ hobby: Hobby) -> some View {
        VStack(alignment: .leading, spacing: Design.Spacing.md) {
            // Header
            HStack(spacing: Design.Spacing.sm) {
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        AnimatedEmojiView(emoji: hobby.displayEmoji, size: 26,
                                          isAnimating: hobby.isSessionActive && !hobby.isPaused)
                        Text(hobby.title)
                            .font(Design.Fonts.cardTitle(size: 17))
                            .foregroundStyle(Design.Colors.textPrimary)
                        if hobby.isSessionActive {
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
                    HStack(spacing: 2) {
                        AnimatedEmojiView(emoji: hobby.achievementTier.icon, size: 16, isAnimating: false)
                        Text(hobby.achievementTier.localizedName)
                            .font(Design.Fonts.label(size: 12))
                            .foregroundStyle(Design.Colors.textTertiary)
                        Text("·")
                            .foregroundStyle(Design.Colors.textTertiary)
                        Text(hobby.achievementTier.hours)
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
                Text(cphString(hobby))
                    .font(Design.Fonts.zenNumber(size: 38))
                    .fontWeight(.bold)
                    .foregroundStyle(Design.Colors.textPrimary)
                    .monospacedDigit()
                Text("/h")
                    .font(Design.Fonts.label(size: 14))
                    .foregroundStyle(Design.Colors.textTertiary)
            }
            
            // Weight indicator
            WeightIndicator(valueIndex: hobby.valueIndex, dotSize: 5)
            
            Divider()
            
            // Stats grid
            HStack(spacing: 0) {
                statCell(label: "总投资", value: "¥\(String(format: "%.0f", hobby.totalCost))")
                Divider().frame(height: 24).opacity(0.6)
                statCell(label: "总时长", value: "\(String(format: "%.1f", hobby.totalHours))h")
                Divider().frame(height: 24).opacity(0.6)
                statCell(label: "装备", value: "\(hobby.hardAssets.count)件")
                Divider().frame(height: 24).opacity(0.6)
                statCell(label: "记录", value: "\(hobby.softAssets.count)次")
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
    
    // MARK: - Empty
    
    private var emptyView: some View {
        VStack(spacing: Design.Spacing.sm) {
            AnimatedEmojiView(emoji: "🎯", size: 28)
            Text("请选择一个爱好")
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
    
    private func cphString(_ hobby: Hobby) -> String {
        let cph = hobby.realtimeCPH(at: currentTime)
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
