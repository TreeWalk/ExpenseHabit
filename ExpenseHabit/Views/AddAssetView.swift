import SwiftUI
import SwiftData

/// 添加爱好的极简表单
struct AddHobbyView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \WidgetConfig.position) private var widgets: [WidgetConfig]
    
    @State private var title: String = ""
    @State private var emoji: String = ""
    @State private var valueIndex: Double = 5
    
    private var isValid: Bool {
        !title.trimmingCharacters(in: .whitespaces).isEmpty
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                Design.Colors.background
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: Design.Spacing.lg) {
                        // 图标选择
                        EmojiPickerButton(emoji: $emoji)
                            .frame(maxWidth: .infinity)
                        
                        // 名称
                        VStack(alignment: .leading, spacing: Design.Spacing.sm) {
                            fieldLabel("爱好名称")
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
                        VStack(alignment: .leading, spacing: Design.Spacing.md) {
                            HStack {
                                fieldLabel("初始期待值")
                                Spacer()
                                Text("\(Int(valueIndex))")
                                    .font(Design.Fonts.delta(size: 28))
                                    .foregroundStyle(Design.Colors.accent)
                                    .monospacedDigit()
                            }
                            
                            WeightIndicator(valueIndex: Int(valueIndex), dotSize: 10)
                                .frame(maxWidth: .infinity)
                            
                            Slider(value: $valueIndex, in: 1...10, step: 1)
                                .tint(Design.Colors.accent)
                            
                            HStack {
                                Text("无感")
                                    .font(Design.Fonts.label(size: 11))
                                    .foregroundStyle(Design.Colors.textTertiary)
                                Spacer()
                                Text("极度热爱")
                                    .font(Design.Fonts.label(size: 11))
                                    .foregroundStyle(Design.Colors.textTertiary)
                            }
                        }
                        .padding(Design.Spacing.md)
                        .background(Design.Colors.card)
                        .clipShape(RoundedRectangle(cornerRadius: Design.Radius.md))
                        .overlay(
                            RoundedRectangle(cornerRadius: Design.Radius.md)
                                .stroke(Design.Colors.cardBorder, lineWidth: 1)
                        )
                        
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
            .navigationTitle("添加爱好")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                        .foregroundStyle(Design.Colors.textSecondary)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") { save() }
                        .foregroundStyle(isValid ? Design.Colors.accent : Design.Colors.textTertiary)
                        .disabled(!isValid)
                        .fontWeight(.semibold)
                }
            }
        }
    }
    
    private func fieldLabel(_ text: String) -> some View {
        Text(text)
            .font(Design.Fonts.label())
            .foregroundStyle(Design.Colors.textSecondary)
    }
    
    private func save() {
        let hobby = Hobby(title: title.trimmingCharacters(in: .whitespaces), emoji: emoji, valueIndex: Int(valueIndex))
        // Hobby init already logs the initial expectation
        modelContext.insert(hobby)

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
