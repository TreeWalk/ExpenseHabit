import SwiftUI
import SwiftData

/// 手动补录时长（软资产）的表单
struct AddSoftAssetView: View {
    @Bindable var skill: Hobby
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
                        // 所属技能
                        HStack(spacing: Design.Spacing.sm) {
                            Image(systemName: "heart.fill")
                                .font(.system(size: 12))
                                .foregroundStyle(Design.Colors.accent)
                            Text(AppLocale.text(zhHans: "添加至「\(skill.title)」", en: "Add to “\(skill.title)”"))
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
                        VStack(alignment: .leading, spacing: Design.Spacing.sm) {
                            fieldLabel("持续时长")
                            
                            TimePickerField(hours: $hours, minutes: $minutes)
                        }
                        
                        // CPH 变化预估
                        if totalDuration > 0 && skill.totalCost > 0 {
                            cphPreview
                        }
                        
                        // 本次体验评分
                        VStack(alignment: .leading, spacing: Design.Spacing.sm) {
                            fieldLabel("本次体验评分")
                            EnjoymentSliderView(score: $enjoymentScore, showBigEmoji: false)
                        }

                        
                        Spacer().frame(height: Design.Spacing.md)
                    }
                    .padding(Design.Spacing.md)
                }
                .scrollDismissesKeyboard(.interactively)
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                        .foregroundStyle(Design.Colors.textSecondary)
                        .appleButtonStyle()
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") { save() }
                        .foregroundStyle(isValid ? Design.Colors.positive : Design.Colors.textTertiary)
                        .disabled(!isValid)
                        .fontWeight(.semibold)
                        .appleButtonStyle()
                }
            }
        }
    }
    
    // MARK: - Components
    
    private var cphPreview: some View {
        let newTotalSeconds = skill.totalSeconds + totalDuration
        let newHours = newTotalSeconds / 3600.0
        let effectiveHours = max(Hobby.cphDataCollectionHours, max(0, newHours))
        let newCPH = effectiveHours > 0 ? skill.totalCost / effectiveHours : 0
        let currentCPH = skill.cph
        let drop = max(0, currentCPH - newCPH)
        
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
    
    private func fieldLabel(_ text: LocalizedStringKey) -> some View {
        Text(text)
            .font(Design.Fonts.label())
            .foregroundStyle(Design.Colors.textSecondary)
    }
    
    // MARK: - Save
    
    private func save() {
        let asset = SoftAsset(
            title: title.trimmingCharacters(in: .whitespaces),
            duration: totalDuration,
            isManual: true  // 手动补录标识
        )
        asset.skill = skill
        skill.softAssets.append(asset)
        
        // Update enjoyment
        skill.updateEnjoyment(score: Int(enjoymentScore), note: "Manual Entry: \(title)")
        
        HapticManager.sessionEnd(crossedThreshold: false)
        dismiss()
    }
}
import SwiftUI

/// 快捷和精细结合的时间选择组件
struct TimePickerField: View {
    @Binding var hours: Double
    @Binding var minutes: Double
    
    // 快捷预设选项
    let presets: [(label: String, h: Double, m: Double)] = [
        ("15m", 0, 15),
        ("30m", 0, 30),
        ("45m", 0, 45),
        ("1h", 1, 0),
        ("2h", 2, 0),
        ("4h", 4, 0)
    ]
    
    // For wheel pickers, we need integer bindings
    private var intHours: Binding<Int> {
        Binding(
            get: { Int(hours) },
            set: { hours = Double($0); HapticManager.selectionChanged() }
        )
    }
    
    private var intMinutes: Binding<Int> {
        Binding(
            get: { Int(minutes) },
            set: { minutes = Double($0); HapticManager.selectionChanged() }
        )
    }
    
    var body: some View {
        VStack(spacing: Design.Spacing.md) {
            // 预设按钮组
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: Design.Spacing.sm) {
                    ForEach(presets, id: \.label) { preset in
                        Button(action: {
                            HapticManager.buttonTapped()
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                hours = preset.h
                                minutes = preset.m
                            }
                        }) {
                            Text(preset.label)
                                .font(Design.Fonts.label(size: 13))
                                .foregroundStyle(
                                    (hours == preset.h && minutes == preset.m)
                                    ? Design.Colors.background
                                    : Design.Colors.textSecondary
                                )
                                .padding(.horizontal, 16)
                                .padding(.vertical, 8)
                                .background(
                                    (hours == preset.h && minutes == preset.m)
                                    ? Design.Colors.positive
                                    : Design.Colors.cardBorder
                                )
                                .clipShape(Capsule())
                        }
                        .buttonStyle(AppleButtonStyle())
                    }
                }
                .padding(.horizontal, Design.Spacing.md)
            }
            .padding(.horizontal, -Design.Spacing.md)
            
            Divider()
            
            // 原生时间选择滚轮
            HStack(spacing: 0) {
                // 小时滚轮
                Picker("Hours", selection: intHours) {
                    ForEach(0..<24) { h in
                        Text("\(h) h").tag(h)
                    }
                }
                .pickerStyle(.wheel)
                .frame(maxWidth: .infinity)
                .clipped()
                
                // 分钟滚轮
                Picker("Minutes", selection: intMinutes) {
                    ForEach(0..<60) { m in
                        Text("\(m) m").tag(m)
                    }
                }
                .pickerStyle(.wheel)
                .frame(maxWidth: .infinity)
                .clipped()
            }
            .frame(height: 140)
        }
        .padding(Design.Spacing.md)
        .background(Design.Colors.card)
        .clipShape(RoundedRectangle(cornerRadius: Design.Radius.md))
        .overlay(
            RoundedRectangle(cornerRadius: Design.Radius.md)
                .stroke(Design.Colors.cardBorder, lineWidth: 1)
        )
    }
}
import SwiftUI

/// 结合触觉反馈的动态情感评分组件
struct EnjoymentSliderView: View {
    @Binding var score: Double
    var showBigEmoji: Bool = true
    
    // 本地状态用于捕捉拖拽中的整数变化，以避免频繁触发震动
    @State private var lastHapticScore: Int = 0
    
    private var intScore: Int {
        Int(score)
    }
    
    private var emojiInfo: (emoji: String, label: String, color: Color) {
        switch intScore {
        case 1...2:
            return ("😫", AppLocale.text(zhHans: "枯燥乏味 / 毫无波澜", en: "Tedious / no spark"), Design.Colors.textTertiary)
        case 3...4:
            return ("🙁", AppLocale.text(zhHans: "差强人意 / 略感无聊", en: "Just okay / a bit dull"), Design.Colors.textSecondary)
        case 5...6:
            return ("😐", AppLocale.text(zhHans: "感觉平平 / 符合预期", en: "So-so / as expected"), Design.Colors.positive.opacity(0.8))
        case 7...8:
            return ("🙂", AppLocale.text(zhHans: "渐入佳境 / 挺有意思", en: "Getting good / pretty fun"), Design.Colors.positive)
        case 9...10:
            return ("🤩", AppLocale.text(zhHans: "极致心流 / 激情爆棚", en: "Peak flow / absolutely thrilling"), Design.Colors.accent)
        default:
            return ("😐", AppLocale.text(zhHans: "感觉平平 / 符合预期", en: "So-so / as expected"), Design.Colors.textSecondary)
        }
    }
    
    var body: some View {
        VStack(spacing: Design.Spacing.lg) {
            // 顶部表情与状态动态展示
            if showBigEmoji {
                VStack(spacing: Design.Spacing.sm) {
                    Text(emojiInfo.emoji)
                        .font(.system(size: 64))
                        .scaleEffect(1.0 + (Double(intScore) - 1) * 0.05)
                        .animation(.interactiveSpring(response: 0.3, dampingFraction: 0.5), value: intScore)
                    
                    Text(emojiInfo.label)
                        .font(Design.Fonts.cardTitle(size: 15))
                        .foregroundStyle(emojiInfo.color)
                        .animation(.easeInOut(duration: 0.2), value: intScore)
                    
                    Text("\(intScore) / 10")
                        .font(Design.Fonts.zenNumber(size: 24))
                        .foregroundStyle(emojiInfo.color)
                        .contentTransition(.numericText())
                }
                .frame(maxWidth: .infinity)
                .padding(.top, Design.Spacing.sm)
            } else {
                HStack(spacing: Design.Spacing.sm) {
                    Text(emojiInfo.emoji)
                        .font(.system(size: 24))
                    Text(emojiInfo.label)
                        .font(Design.Fonts.cardTitle(size: 13))
                        .foregroundStyle(emojiInfo.color)
                    Spacer()
                    Text("\(intScore) / 10")
                        .font(Design.Fonts.zenNumber(size: 20))
                        .foregroundStyle(emojiInfo.color)
                        .contentTransition(.numericText())
                }
            }
            
            // 交互式 10 档进度条
            ZStack(alignment: .leading) {
                // 背景槽
                GeometryReader { geometry in
                    let stepWidth = geometry.size.width / 10
                    
                    ZStack(alignment: .leading) {
                        // 底部槽
                        Capsule()
                            .fill(Design.Colors.cardBorder)
                            .frame(height: 24)
                        
                        // 填充槽
                        Capsule()
                            .fill(emojiInfo.color)
                            .frame(width: CGFloat(score) * stepWidth, height: 24)
                            .animation(.interactiveSpring(response: 0.2, dampingFraction: 0.7), value: score)
                        
                        // 分段指示器
                        HStack(spacing: 0) {
                            ForEach(1...10, id: \.self) { step in
                                Rectangle()
                                    .fill(Color.clear)
                                    .frame(width: stepWidth, height: 24)
                                    .overlay(
                                        Rectangle()
                                            .fill(Design.Colors.background.opacity(0.3))
                                            .frame(width: 1, height: 12),
                                        alignment: .trailing
                                    )
                                    .contentShape(Rectangle())
                                    .onTapGesture {
                                        HapticManager.selectionChanged()
                                        withAnimation(.interactiveSpring(response: 0.2, dampingFraction: 0.6)) {
                                            score = Double(step)
                                        }
                                    }
                            }
                        }
                    }
                    .gesture(
                        DragGesture(minimumDistance: 0)
                            .onChanged { value in
                                let x = min(max(value.location.x, 0), geometry.size.width)
                                let newScore = (x / stepWidth).rounded(.up)
                                let boundedScore = max(1, min(10, newScore))
                                
                                score = boundedScore
                                
                                if Int(boundedScore) != lastHapticScore {
                                    HapticManager.selectionChanged()
                                    lastHapticScore = Int(boundedScore)
                                }
                            }
                    )
                }
                .frame(height: 24)
            }
            
            // 两端提示文本
            HStack {
                Text(AppLocale.text(zhHans: "无感", en: "No feeling"))
                    .font(Design.Fonts.label(size: 11))
                    .foregroundStyle(Design.Colors.textTertiary)
                Spacer()
                Text(AppLocale.text(zhHans: "极度热爱", en: "Love it"))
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
        .onAppear {
            lastHapticScore = Int(score)
        }
    }
}
