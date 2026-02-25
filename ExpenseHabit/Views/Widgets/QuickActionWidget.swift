import SwiftUI

/// 快捷操作 Widget — 添加技能 / 开始计时
struct QuickActionWidget: View {
    let size: WidgetSize
    let onAddSkill: () -> Void
    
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
        Button(action: onAddSkill) {
            VStack(spacing: Design.Spacing.sm) {
                ZStack {
                    Circle()
                        .fill(Design.Colors.accent.opacity(0.1))
                        .frame(width: 44, height: 44)
                    Image(systemName: "plus")
                        .font(.system(size: 20, weight: .medium))
                        .foregroundStyle(Design.Colors.accent)
                }
                
                Text("添加技能")
                    .font(Design.Fonts.label(size: 11))
                    .foregroundStyle(Design.Colors.textSecondary)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - Medium
    
    private var mediumView: some View {
        HStack(spacing: Design.Spacing.md) {
            Button(action: onAddSkill) {
                VStack(spacing: Design.Spacing.sm) {
                    ZStack {
                        Circle()
                            .fill(Design.Colors.accent.opacity(0.1))
                            .frame(width: 40, height: 40)
                        Image(systemName: "plus")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundStyle(Design.Colors.accent)
                    }
                    Text("添加技能")
                        .font(Design.Fonts.label(size: 11))
                        .foregroundStyle(Design.Colors.textSecondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .buttonStyle(.plain)
            
            Divider()
            
            Button(action: onAddSkill) {
                VStack(spacing: Design.Spacing.sm) {
                    ZStack {
                        Circle()
                            .fill(Design.Colors.positive.opacity(0.1))
                            .frame(width: 40, height: 40)
                        Image(systemName: "play.fill")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundStyle(Design.Colors.positive)
                    }
                    Text("开始计时")
                        .font(Design.Fonts.label(size: 11))
                        .foregroundStyle(Design.Colors.textSecondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .buttonStyle(.plain)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
