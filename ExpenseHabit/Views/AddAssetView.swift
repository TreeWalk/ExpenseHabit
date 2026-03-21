import SwiftUI
import SwiftData

/// 添加技能的极简表单
struct AddSkillView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \WidgetConfig.position) private var widgets: [WidgetConfig]
    
    @State private var title: String = ""
    @State private var emoji: String = ""
    @State private var valueIndex: Double = 5
    
    private var isValid: Bool {
        !title.trimmingCharacters(in: .whitespaces).isEmpty
    }
    
    @State private var showEmojiPicker = false

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottomTrailing) {
                Design.Colors.background
                    .ignoresSafeArea()
                
                // Premium background watermark
                Image("skillicon")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 300, height: 300)
                    .foregroundStyle(Design.Colors.textTertiary)
                    .opacity(0.04)
                    .offset(x: 50, y: 50)
                
                ScrollView {
                    VStack(spacing: Design.Spacing.lg) {
                        // 图标选择 — 点击弹出 picker
                        Button(action: { showEmojiPicker = true }) {
                            VStack(spacing: Design.Spacing.sm) {
                                AnimatedEmojiView(
                                    emoji: emoji.isEmpty ? Hobby.defaultEmoji : emoji,
                                    size: 64,
                                    isAnimating: false
                                )
                                .frame(width: 80, height: 80)
                                .background(Design.Colors.card)
                                .clipShape(RoundedRectangle(cornerRadius: Design.Radius.md))
                                .overlay(
                                    RoundedRectangle(cornerRadius: Design.Radius.md)
                                        .stroke(Design.Colors.cardBorder, lineWidth: 1)
                                )

                                Text("点击更换表情")
                                    .font(Design.Fonts.label(size: 12))
                                    .foregroundStyle(Design.Colors.accent)
                            }
                        }
                        .appleButtonStyle()
                        .frame(maxWidth: .infinity)
                        .sheet(isPresented: $showEmojiPicker) {
                            AnimatedEmojiPicker(selectedEmoji: $emoji)
                                .presentationDetents([.large])
                                .presentationDragIndicator(.visible)
                        }
                        
                        // 名称
                        VStack(alignment: .leading, spacing: Design.Spacing.sm) {
                            fieldLabel("技能名称")
                            TextField("例如：摄影、吉他、滑雪", text: $title)
                                .textFieldStyle(.plain)
                                .font(Design.Fonts.body(size: 17))
                                .padding(Design.Spacing.md)
                                .background(Design.Colors.card)
                                .clipShape(RoundedRectangle(cornerRadius: Design.Radius.sm))
                                .overlay(
                                    RoundedRectangle(cornerRadius: Design.Radius.sm)
                                        .stroke(Design.Colors.cardBorder, lineWidth: 1)
                                )
                        }
                        
                        // 初始期待值
                        VStack(alignment: .leading, spacing: Design.Spacing.sm) {
                            fieldLabel("初始期待值")
                            EnjoymentSliderView(score: $valueIndex)
                        }
                        
                        // 引导说明
                        HStack(spacing: Design.Spacing.sm) {
                            Image(systemName: "info.circle")
                                .foregroundStyle(Design.Colors.textTertiary)
                            Text("创建后，可在详情页添加器材（硬资产）和记录时间（软资产）")
                                .font(Design.Fonts.label(size: 12))
                                .foregroundStyle(Design.Colors.textTertiary)
                        }
                        .padding(Design.Spacing.md)
                        .background(Design.Colors.textPrimary.opacity(0.03))
                        .clipShape(RoundedRectangle(cornerRadius: Design.Radius.sm))
                        
                        Spacer().frame(height: Design.Spacing.md)
                    }
                    .padding(Design.Spacing.md)
                }
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                        .foregroundStyle(Design.Colors.textSecondary)
                        .appleButtonStyle()
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") { save() }
                        .foregroundStyle(isValid ? Design.Colors.accent : Design.Colors.textTertiary)
                        .disabled(!isValid)
                        .fontWeight(.semibold)
                        .appleButtonStyle()
                }
            }
        }
    }
    
    private func fieldLabel(_ text: LocalizedStringKey) -> some View {
        Text(text)
            .font(Design.Fonts.label())
            .foregroundStyle(Design.Colors.textSecondary)
    }
    
    private func save() {
        let skill = Hobby(title: title.trimmingCharacters(in: .whitespaces), emoji: emoji, valueIndex: Int(valueIndex))
        // Hobby init already logs the initial expectation
        modelContext.insert(skill)

        // If the home is empty, bootstrap default widgets so users can see cards right away.
        if widgets.isEmpty {
            for widget in WidgetConfig.defaultWidgets() {
                modelContext.insert(widget)
            }
        }

        try? modelContext.save()
        HapticManager.sessionStart()
        dismiss()
    }
}
