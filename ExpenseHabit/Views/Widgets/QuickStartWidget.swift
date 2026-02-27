import SwiftUI
import SwiftData

/// 快捷开始 Widget — 快速选择技能开始计时
struct QuickStartWidget: View {
    let size: WidgetSize
    @Query(sort: \Hobby.createdAt, order: .reverse) private var hobbies: [Hobby]
    @Environment(\.modelContext) private var modelContext
    
    /// Skills that are not currently in session
    private var availableSkills: [Hobby] {
        hobbies.filter { !$0.isSessionActive }
    }
    
    var body: some View {
        switch size {
        case .small:
            smallView
        case .medium, .large:
            mediumView
        }
    }
    
    // MARK: - Small
    
    private var smallView: some View {
        Group {
            if let first = availableSkills.first {
                Button(action: { startSession(first) }) {
                    VStack(spacing: Design.Spacing.sm) {
                        ZStack {
                            Circle()
                                .fill(Design.Colors.positive.opacity(0.1))
                                .frame(width: 44, height: 44)
                            
                            Text(first.displayEmoji)
                                .font(.system(size: 20))
                        }
                        
                        HStack(spacing: 3) {
                            Image(systemName: "play.fill")
                                .font(.system(size: 8))
                            Text("开始")
                                .font(Design.Fonts.label(size: 11))
                        }
                        .foregroundStyle(Design.Colors.positive)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
                .buttonStyle(.plain)
            } else if !hobbies.isEmpty {
                // All skills are in session
                VStack(spacing: Design.Spacing.sm) {
                    Image(systemName: "checkmark.circle")
                        .font(.system(size: 24))
                        .foregroundStyle(Design.Colors.positive)
                    Text("全部进行中")
                        .font(Design.Fonts.label(size: 10))
                        .foregroundStyle(Design.Colors.textTertiary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                VStack(spacing: Design.Spacing.sm) {
                    Image(systemName: "plus.circle")
                        .font(.system(size: 24))
                        .foregroundStyle(Design.Colors.textTertiary)
                    Text("添加技能")
                        .font(Design.Fonts.label(size: 10))
                        .foregroundStyle(Design.Colors.textTertiary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
    }
    
    // MARK: - Medium
    
    private var mediumView: some View {
        VStack(spacing: Design.Spacing.sm) {
            HStack {
                Text("快捷开始")
                    .font(Design.Fonts.label(size: 11))
                    .foregroundStyle(Design.Colors.textTertiary)
                Spacer()
                Image(systemName: "bolt.fill")
                    .font(.system(size: 10))
                    .foregroundStyle(Design.Colors.accent.opacity(0.5))
            }
            
            if availableSkills.isEmpty && hobbies.isEmpty {
                Text("暂无技能")
                    .font(Design.Fonts.body(size: 12))
                    .foregroundStyle(Design.Colors.textTertiary)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if availableSkills.isEmpty {
                Text("全部技能已在计时中")
                    .font(Design.Fonts.body(size: 12))
                    .foregroundStyle(Design.Colors.positive)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                HStack(spacing: Design.Spacing.sm) {
                    ForEach(Array(availableSkills.prefix(4))) { skill in
                        Button(action: { startSession(skill) }) {
                            VStack(spacing: 4) {
                                ZStack {
                                    Circle()
                                        .fill(Design.Colors.morandiColor(for: skill.title).opacity(0.3))
                                        .frame(width: 36, height: 36)
                                    Text(skill.displayEmoji)
                                        .font(.system(size: 16))
                                }
                                
                                Text(skill.title)
                                    .font(.system(size: 9, weight: .medium, design: .rounded))
                                    .foregroundStyle(Design.Colors.textPrimary)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.6)
                            }
                            .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .frame(maxHeight: .infinity)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    // MARK: - Actions
    
    private func startSession(_ hobby: Hobby) {
        HapticManager.sessionStart()
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            hobby.startSession()
        }
        try? modelContext.save()
    }
}
