import SwiftUI
import SwiftData

/// 爱好 CPH Widget — 显示单个爱好的实时 CPH
struct HobbyCPHWidget: View {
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
                    mediumView(hobby) // fallback to medium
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
            HStack(spacing: 4) {
                AnimatedEmojiView(emoji: hobby.displayEmoji, size: 18,
                                  isAnimating: hobby.isSessionActive && !hobby.isPaused)
                    .activeEmojiBreathe(hobby.isSessionActive)
                Text(hobby.title)
                    .font(Design.Fonts.label(size: 12))
                    .foregroundStyle(Design.Colors.textSecondary)
                    .lineLimit(1)
                if hobby.isSessionActive {
                    Circle()
                        .fill(Design.Colors.positive)
                        .frame(width: 6, height: 6)
                }
            }
            
            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Text("¥")
                    .font(Design.Fonts.label(size: 12))
                    .foregroundStyle(Design.Colors.textSecondary)
                Text(cphString(hobby))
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
    
    private func mediumView(_ hobby: Hobby) -> some View {
        HStack(spacing: Design.Spacing.md) {
            VStack(alignment: .leading, spacing: Design.Spacing.sm) {
                HStack(spacing: 4) {
                    AnimatedEmojiView(emoji: hobby.displayEmoji, size: 22,
                                      isAnimating: hobby.isSessionActive && !hobby.isPaused)
                        .activeEmojiBreathe(hobby.isSessionActive)
                    Text(hobby.title)
                        .font(Design.Fonts.cardTitle(size: 15))
                        .foregroundStyle(Design.Colors.textPrimary)
                        .lineLimit(1)
                    if hobby.isSessionActive {
                        Circle()
                            .fill(Design.Colors.positive)
                            .frame(width: 8, height: 8)
                    }
                }
                
                HStack(alignment: .firstTextBaseline, spacing: 2) {
                    Text("¥")
                        .font(Design.Fonts.label(size: 14))
                        .foregroundStyle(Design.Colors.textSecondary)
                    Text(cphString(hobby))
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
                WeightIndicator(valueIndex: hobby.valueIndex, dotSize: 4)
                
                Text("爽感 \(hobby.valueIndex)/10")
                    .font(Design.Fonts.label(size: 10))
                    .foregroundStyle(Design.Colors.textTertiary)
                
                HStack(spacing: 4) {
                    AnimatedEmojiView(emoji: hobby.achievementTier.icon, size: 14, isAnimating: false)
                    Text(hobby.achievementTier.localizedName)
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
            Text("💰")
                .font(.system(size: 24))
            Text("添加爱好后显示")
                .font(Design.Fonts.label(size: 11))
                .foregroundStyle(Design.Colors.textTertiary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    // MARK: - Helpers
    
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
