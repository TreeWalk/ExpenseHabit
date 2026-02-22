import SwiftUI
import SwiftData

/// 爱好列表迷你版 Widget — 卡片网格预览
struct HobbyListWidget: View {
    let size: WidgetSize
    @Query(sort: \Hobby.createdAt, order: .reverse) private var hobbies: [Hobby]
    @State private var currentTime = Date()
    
    private var shouldTick: Bool {
        hobbies.contains(where: \.isSessionActive)
    }
    
    private var displayCount: Int {
        switch size {
        case .small: return 1
        case .medium: return 3
        case .large: return 6
        }
    }
    
    var body: some View {
        Group {
            switch size {
            case .small:
                smallView
            case .medium:
                mediumView
            case .large:
                largeView
            }
        }
        .task(id: shouldTick) {
            await runClockIfNeeded(shouldTick)
        }
    }
    
    // MARK: - Small (shouldn't appear, but fallback)
    
    private var smallView: some View {
        VStack(spacing: Design.Spacing.sm) {
            Text("📋")
                .font(.system(size: 20))
            Text("\(hobbies.count) 个爱好")
                .font(Design.Fonts.label(size: 12))
                .foregroundStyle(Design.Colors.textSecondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    // MARK: - Medium
    
    private var mediumView: some View {
        VStack(alignment: .leading, spacing: Design.Spacing.sm) {
            HStack {
                Text("我的爱好")
                    .font(Design.Fonts.label(size: 12))
                    .foregroundStyle(Design.Colors.textTertiary)
                Spacer()
                Text("\(hobbies.count) 个")
                    .font(Design.Fonts.label(size: 10))
                    .foregroundStyle(Design.Colors.textTertiary)
            }
            
            if hobbies.isEmpty {
                Text("还没有添加爱好")
                    .font(Design.Fonts.label(size: 12))
                    .foregroundStyle(Design.Colors.textTertiary)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ForEach(hobbies.prefix(displayCount)) { hobby in
                    miniHobbyRow(hobby)
                }
                
                if hobbies.count > displayCount {
                    Text("还有 \(hobbies.count - displayCount) 个...")
                        .font(Design.Fonts.label(size: 10))
                        .foregroundStyle(Design.Colors.textTertiary)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
    
    // MARK: - Large
    
    private var largeView: some View {
        VStack(alignment: .leading, spacing: Design.Spacing.sm) {
            HStack {
                Text("我的爱好")
                    .font(Design.Fonts.cardTitle(size: 14))
                    .foregroundStyle(Design.Colors.textPrimary)
                Spacer()
                Text("\(hobbies.count) 个")
                    .font(Design.Fonts.label(size: 11))
                    .foregroundStyle(Design.Colors.textTertiary)
            }
            
            if hobbies.isEmpty {
                VStack(spacing: Design.Spacing.sm) {
                    Text("📦")
                        .font(.system(size: 32))
                    Text("还没有添加爱好")
                        .font(Design.Fonts.body())
                        .foregroundStyle(Design.Colors.textTertiary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: Design.Spacing.sm) {
                    ForEach(hobbies.prefix(displayCount)) { hobby in
                        miniHobbyCard(hobby)
                    }
                }
                
                if hobbies.count > displayCount {
                    Text("查看全部 →")
                        .font(Design.Fonts.label(size: 11))
                        .foregroundStyle(Design.Colors.accent)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
    
    // MARK: - Mini Components
    
    private func miniHobbyRow(_ hobby: Hobby) -> some View {
        HStack(spacing: Design.Spacing.sm) {
            if hobby.isSessionActive {
                Circle()
                    .fill(Design.Colors.positive)
                    .frame(width: 6, height: 6)
            }
            AnimatedEmojiView(emoji: hobby.displayEmoji, size: 18,
                              isAnimating: hobby.isSessionActive && !hobby.isPaused)
            Text(hobby.title)
                .font(Design.Fonts.body(size: 13))
                .foregroundStyle(Design.Colors.textPrimary)
                .lineLimit(1)
            Spacer()
            Text(cphString(hobby))
                .font(Design.Fonts.label(size: 11))
                .foregroundStyle(Design.Colors.textSecondary)
                .monospacedDigit()
        }
    }
    
    private func miniHobbyCard(_ hobby: Hobby) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                AnimatedEmojiView(emoji: hobby.displayEmoji, size: 16,
                                  isAnimating: hobby.isSessionActive && !hobby.isPaused)
                Text(hobby.title)
                    .font(Design.Fonts.label(size: 11))
                    .foregroundStyle(Design.Colors.textPrimary)
                    .lineLimit(1)
                Spacer()
                if hobby.isSessionActive {
                    Circle()
                        .fill(Design.Colors.positive)
                        .frame(width: 5, height: 5)
                }
            }
            Text(cphString(hobby))
                .font(Design.Fonts.delta(size: 13))
                .foregroundStyle(Design.Colors.textPrimary)
                .monospacedDigit()
            WeightIndicator(valueIndex: hobby.valueIndex, dotSize: 3)
        }
        .padding(Design.Spacing.sm)
        .background(Design.Colors.background)
        .clipShape(RoundedRectangle(cornerRadius: Design.Radius.sm))
    }
    
    // MARK: - Helpers
    
    private func cphString(_ hobby: Hobby) -> String {
        let cph = hobby.realtimeCPH(at: currentTime)
        return cph.isInfinite ? "—" : "¥\(String(format: "%.0f", cph))/h"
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
