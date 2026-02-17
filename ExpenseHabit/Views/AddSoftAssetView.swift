import SwiftUI
import SwiftData

/// 手动补录时长（软资产）的表单
struct AddSoftAssetView: View {
    @Bindable var hobby: Hobby
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var title: String = ""
    @State private var hours: Double = 0
    @State private var minutes: Double = 30
    @State private var enjoymentScore: Double = 5
    
    private var totalDuration: TimeInterval {
        (hours * 3600) + (minutes * 60)
    }
    
    private var isValid: Bool {
        !title.trimmingCharacters(in: .whitespaces).isEmpty && totalDuration > 0
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                Design.Colors.background
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: Design.Spacing.lg) {
                        // 所属爱好
                        HStack(spacing: Design.Spacing.sm) {
                            Image(systemName: "heart.fill")
                                .font(.system(size: 12))
                                .foregroundStyle(Design.Colors.accent)
                            Text("添加至「\(hobby.title)」")
                                .font(Design.Fonts.label(size: 13))
                                .foregroundStyle(Design.Colors.textSecondary)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        
                        // 标题
                        VStack(alignment: .leading, spacing: Design.Spacing.sm) {
                            fieldLabel("练习内容")
                            TextField("例如：人像拍摄、扫弦练习", text: $title)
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
                        
                        // 时长输入
                        VStack(alignment: .leading, spacing: Design.Spacing.md) {
                            fieldLabel("持续时长")
                            
                            HStack(spacing: Design.Spacing.lg) {
                                // 小时
                                VStack(spacing: 4) {
                                    Text("\(Int(hours))")
                                        .font(Design.Fonts.zenNumber(size: 36))
                                        .foregroundStyle(Design.Colors.textPrimary)
                                    Text("小时")
                                        .font(Design.Fonts.label(size: 11))
                                        .foregroundStyle(Design.Colors.textTertiary)
                                }
                                .frame(maxWidth: .infinity)
                                
                                Text(":")
                                    .font(Design.Fonts.zenNumber(size: 28))
                                    .foregroundStyle(Design.Colors.textTertiary)
                                
                                // 分钟
                                VStack(spacing: 4) {
                                    Text(String(format: "%02d", Int(minutes)))
                                        .font(Design.Fonts.zenNumber(size: 36))
                                        .foregroundStyle(Design.Colors.textPrimary)
                                    Text("分钟")
                                        .font(Design.Fonts.label(size: 11))
                                        .foregroundStyle(Design.Colors.textTertiary)
                                }
                                .frame(maxWidth: .infinity)
                            }
                            .padding(.vertical, Design.Spacing.md)
                            
                            // 小时滑块
                            VStack(spacing: 2) {
                                Slider(value: $hours, in: 0...12, step: 1)
                                    .tint(Design.Colors.positive)
                                HStack {
                                    Text("0h")
                                        .font(Design.Fonts.label(size: 10))
                                        .foregroundStyle(Design.Colors.textTertiary)
                                    Spacer()
                                    Text("12h")
                                        .font(Design.Fonts.label(size: 10))
                                        .foregroundStyle(Design.Colors.textTertiary)
                                }
                            }
                            
                            // 分钟滑块
                            VStack(spacing: 2) {
                                Slider(value: $minutes, in: 0...55, step: 5)
                                    .tint(Design.Colors.positive)
                                HStack {
                                    Text("0m")
                                        .font(Design.Fonts.label(size: 10))
                                        .foregroundStyle(Design.Colors.textTertiary)
                                    Spacer()
                                    Text("55m")
                                        .font(Design.Fonts.label(size: 10))
                                        .foregroundStyle(Design.Colors.textTertiary)
                                }
                            }
                        }
                        .padding(Design.Spacing.md)
                        .background(Design.Colors.card)
                        .clipShape(RoundedRectangle(cornerRadius: Design.Radius.md))
                        .overlay(
                            RoundedRectangle(cornerRadius: Design.Radius.md)
                                .stroke(Design.Colors.cardBorder, lineWidth: 1)
                        )
                        
                        // CPH 变化预估
                        if totalDuration > 0 && hobby.totalCost > 0 {
                            cphPreview
                        }
                        
                        // 本次体验评分
                        VStack(alignment: .leading, spacing: Design.Spacing.md) {
                            HStack {
                                fieldLabel("本次体验评分")
                                Spacer()
                                Text("\(Int(enjoymentScore))")
                                    .font(Design.Fonts.delta(size: 20))
                                    .foregroundStyle(Design.Colors.accent)
                            }
                            
                            HStack {
                                Image(systemName: "face.dashed")
                                Slider(value: $enjoymentScore, in: 1...10, step: 1)
                                    .tint(Design.Colors.accent)
                                Image(systemName: "face.smiling.inverse")
                            }
                            .foregroundStyle(Design.Colors.accent)
                        }
                        .padding(Design.Spacing.md)
                        .background(Design.Colors.card)
                        .clipShape(RoundedRectangle(cornerRadius: Design.Radius.md))
                        .overlay(
                            RoundedRectangle(cornerRadius: Design.Radius.md)
                                .stroke(Design.Colors.cardBorder, lineWidth: 1)
                        )

                        
                        Spacer().frame(height: Design.Spacing.md)
                    }
                    .padding(Design.Spacing.md)
                }
                .scrollDismissesKeyboard(.interactively)
            }
            .navigationTitle("补录时长")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                        .foregroundStyle(Design.Colors.textSecondary)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") { save() }
                        .foregroundStyle(isValid ? Design.Colors.positive : Design.Colors.textTertiary)
                        .disabled(!isValid)
                        .fontWeight(.semibold)
                }
            }
        }
    }
    
    // MARK: - Components
    
    private var cphPreview: some View {
        let newTotalSeconds = hobby.totalSeconds + totalDuration
        let newHours = newTotalSeconds / 3600.0
        let newCPH = newHours > 0 ? hobby.totalCost / newHours : 0
        let currentCPH = hobby.cph
        let drop = currentCPH.isInfinite ? 0 : max(0, currentCPH - newCPH)
        
        return HStack(spacing: Design.Spacing.sm) {
            Image(systemName: "arrow.down.right")
                .foregroundStyle(Design.Colors.positive)
            VStack(alignment: .leading, spacing: 2) {
                Text("添加后 CPH 预估")
                    .font(Design.Fonts.label(size: 12))
                    .foregroundStyle(Design.Colors.textSecondary)
                HStack(spacing: Design.Spacing.sm) {
                    Text("¥\(String(format: "%.1f", newCPH))/h")
                        .font(Design.Fonts.delta(size: 16))
                        .foregroundStyle(Design.Colors.positive)
                        .monospacedDigit()
                    if drop > 0 {
                        Text("↓\(String(format: "%.1f", drop))")
                            .font(Design.Fonts.label(size: 12))
                            .foregroundStyle(Design.Colors.positive)
                    }
                }
            }
            Spacer()
        }
        .padding(Design.Spacing.md)
        .background(Design.Colors.positive.opacity(0.06))
        .clipShape(RoundedRectangle(cornerRadius: Design.Radius.sm))
    }
    
    private func fieldLabel(_ text: String) -> some View {
        Text(text)
            .font(Design.Fonts.label())
            .foregroundStyle(Design.Colors.textSecondary)
    }
    
    // MARK: - Save
    
    private func save() {
        let asset = SoftAsset(
            title: title.trimmingCharacters(in: .whitespaces),
            duration: totalDuration
        )
        asset.hobby = hobby
        hobby.softAssets.append(asset)
        
        // Update enjoyment
        hobby.updateEnjoyment(score: Int(enjoymentScore), note: "Manual Entry: \(title)")
        
        HapticManager.sessionEnd(crossedThreshold: false)
        dismiss()
    }
}
