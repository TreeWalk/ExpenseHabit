import SwiftUI
import SwiftData

/// Widget 画廊 — 添加新 Widget 的选择界面（实时预览 + 滑动切换尺寸）
struct WidgetEditorView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \WidgetConfig.position) private var existingWidgets: [WidgetConfig]
    @Query(sort: \Hobby.createdAt, order: .reverse) private var hobbies: [Hobby]
    
    /// 每个 widget type 当前展示的尺寸 index
    @State private var sizePageIndices: [WidgetType: Int] = [:]
    
    /// 需要选择技能的待添加 widget（type + size）
    @State private var pendingSkillWidget: (type: WidgetType, size: WidgetSize)?
    @State private var showingSkillPicker = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                Design.Colors.background
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: Design.Spacing.lg) {
                        // Header
                        VStack(spacing: Design.Spacing.sm) {
                            Text("选择要添加的组件")
                                .font(Design.Fonts.cardTitle(size: 18))
                                .foregroundStyle(Design.Colors.textPrimary)
                            Text("左右滑动预览不同尺寸，点击添加到首页")
                                .font(Design.Fonts.label(size: 13))
                                .foregroundStyle(Design.Colors.textTertiary)
                        }
                        .padding(.top, Design.Spacing.md)
                        
                        // Widget type list
                        ForEach(WidgetType.allCases, id: \.self) { type in
                            widgetTypeCard(type)
                        }
                    }
                    .padding(Design.Spacing.md)
                }
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("关闭") {
                        dismiss()
                    }
                    .foregroundStyle(Design.Colors.accent)
                    .appleButtonStyle()
                }
            }
            .sheet(isPresented: $showingSkillPicker) {
                skillPickerSheet
            }
        }
    }
    
    // MARK: - Widget Type Card
    
    private func widgetTypeCard(_ type: WidgetType) -> some View {
        let sizes = type.supportedSizes
        let currentIndex = sizePageIndices[type] ?? 0
        let currentSize = sizes.indices.contains(currentIndex) ? sizes[currentIndex] : sizes[0]
        
        return VStack(spacing: 0) {
            // Title row
            HStack(spacing: Design.Spacing.sm) {
                Text(type.icon)
                    .font(.system(size: 24))
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(type.displayName)
                        .font(Design.Fonts.cardTitle(size: 15))
                        .foregroundStyle(Design.Colors.textPrimary)
                    Text(type.description)
                        .font(Design.Fonts.label(size: 12))
                        .foregroundStyle(Design.Colors.textTertiary)
                }
                
                Spacer()
            }
            .padding(.horizontal, Design.Spacing.md)
            .padding(.top, Design.Spacing.md)
            .padding(.bottom, Design.Spacing.sm)
            
            // Live preview carousel
            TabView(selection: Binding(
                get: { sizePageIndices[type] ?? 0 },
                set: { sizePageIndices[type] = $0 }
            )) {
                ForEach(Array(sizes.enumerated()), id: \.offset) { index, size in
                    livePreviewPage(type: type, size: size)
                        .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .frame(height: previewHeight(for: currentSize))
            .animation(.spring(response: 0.4, dampingFraction: 0.75), value: currentIndex)
            
            // Size indicator dots + label
            HStack(spacing: Design.Spacing.md) {
                // Page dots
                HStack(spacing: 6) {
                    ForEach(Array(sizes.enumerated()), id: \.offset) { index, size in
                        Circle()
                            .fill(index == currentIndex
                                  ? Design.Colors.accent
                                  : Design.Colors.dotInactive)
                            .frame(width: 6, height: 6)
                    }
                }
                
                Text(currentSize.displayName)
                    .font(Design.Fonts.label(size: 12))
                    .foregroundStyle(Design.Colors.textSecondary)
                    .animation(.none, value: currentIndex)
                
                Spacer()
                
                // Add button
                Button(action: { addWidget(type: type, size: currentSize) }) {
                    HStack(spacing: 4) {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 14))
                        Text("添加")
                            .font(Design.Fonts.label(size: 13))
                    }
                    .foregroundStyle(Design.Colors.accent)
                }
                .buttonStyle(AppleButtonStyle())
            }
            .padding(.horizontal, Design.Spacing.md)
            .padding(.vertical, Design.Spacing.sm)
        }
        .background(Design.Colors.card)
        .clipShape(RoundedRectangle(cornerRadius: Design.Radius.md))
        .overlay(
            RoundedRectangle(cornerRadius: Design.Radius.md)
                .stroke(Design.Colors.cardBorder, lineWidth: 1)
        )
    }
    
    // MARK: - Live Preview Page
    
    private func livePreviewPage(type: WidgetType, size: WidgetSize) -> some View {
        // Use a fixed-height container; the inner card is sized proportionally
        GeometryReader { geo in
            let cardWidth = previewCardWidth(for: size, in: geo.size.width)
            let cardHeight = previewCardHeight(for: size)
            
            HStack {
                Spacer()
                previewContent(type: type, size: size)
                    .padding(Design.Spacing.md)
                    .frame(width: cardWidth, height: cardHeight)
                    .background(Design.Colors.background)
                    .clipShape(RoundedRectangle(cornerRadius: Design.Radius.md))
                    .overlay(
                        RoundedRectangle(cornerRadius: Design.Radius.md)
                            .stroke(Design.Colors.cardBorder, lineWidth: 1)
                    )
                    .shadow(color: .black.opacity(0.04), radius: 4, y: 2)
                Spacer()
            }
            .frame(maxHeight: .infinity)
        }
        .padding(.horizontal, Design.Spacing.md)
    }
    
    // MARK: - Preview Content (routes to actual widget)
    
    @ViewBuilder
    private func previewContent(type: WidgetType, size: WidgetSize) -> some View {
        switch type {
        case .budgetStatus:
            BudgetWidget(size: size)
        case .skillCPH:
            SkillCPHWidget(size: size, boundSkillTitle: nil)
        case .portfolioSummary:
            SummaryWidget(size: size)
        case .activeSession:
            ActiveSessionWidget(size: size)
        case .skillList:
            SkillListWidget(size: size)
        case .quickAction:
            QuickActionWidget(size: size, onAddSkill: {})
        case .topSkill:
            TopSkillWidget(size: size)
        case .skillDetail:
            SkillDetailWidget(size: size, boundSkillTitle: nil)
        case .pieChart:
            PieChartWidget(size: size)
        case .barChart:
            BarChartWidget(size: size)
        case .weekOverview:
            WeekWidget(size: size)
        case .calendarHeatmap:
            CalendarWidget(size: size)
        case .quickRecord:
            QuickRecordWidget(size: size)
        case .quickStart:
            QuickStartWidget(size: size)
        case .monthlyExpense:
            MonthlyExpenseWidget(size: size)
        }
    }
    
    // MARK: - Size Calculations
    
    /// Width of the preview card relative to available space
    private func previewCardWidth(for size: WidgetSize, in availableWidth: CGFloat) -> CGFloat {
        switch size {
        case .small:  return availableWidth * 0.42   // ~half width — clearly smaller
        case .medium: return availableWidth * 0.85   // most of the width
        case .large:  return availableWidth * 0.85   // same width, taller
        }
    }
    
    /// Height of the preview card
    private func previewCardHeight(for size: WidgetSize) -> CGFloat {
        switch size {
        case .small:  return 120
        case .medium: return 100
        case .large:  return 240
        }
    }
    
    /// Total height for the TabView container
    private func previewHeight(for size: WidgetSize) -> CGFloat {
        switch size {
        case .small:  return 150
        case .medium: return 130
        case .large:  return 270
        }
    }
    
    // MARK: - Actions
    
    private func addWidget(type: WidgetType, size: WidgetSize) {
        HapticManager.buttonTapped()
        // For widgets that need a skill binding, show picker first
        if type.needsSkillBinding {
            pendingSkillWidget = (type: type, size: size)
            showingSkillPicker = true
        } else {
            insertWidget(type: type, size: size, skillTitle: nil)
        }
    }
    
    private func insertWidget(type: WidgetType, size: WidgetSize, skillTitle: String?) {
        let nextPosition = (existingWidgets.map(\.position).max() ?? -1) + 1
        let newWidget = WidgetConfig(type: type, size: size, position: nextPosition, boundSkillTitle: skillTitle)
        modelContext.insert(newWidget)
        try? modelContext.save()
        dismiss()
    }
    
    // MARK: - Hobby Picker Sheet
    
    private var skillPickerSheet: some View {
        WidgetSkillPickerSheetView(
            pendingSkillWidget: pendingSkillWidget,
            onCancel: {
                showingSkillPicker = false
                pendingSkillWidget = nil
            },
            onSelect: { type, size, skillTitle in
                insertWidget(type: type, size: size, skillTitle: skillTitle)
                showingSkillPicker = false
            }
        )
        .presentationDetents([.medium, .large])
    }
}

struct WidgetSkillPickerSheetView: View {
    @Query(sort: \Hobby.createdAt, order: .reverse) private var hobbies: [Hobby]

    let pendingSkillWidget: (type: WidgetType, size: WidgetSize)?
    let onCancel: () -> Void
    let onSelect: (WidgetType, WidgetSize, String) -> Void

    var body: some View {
        NavigationStack {
            ZStack {
                Design.Colors.background
                    .ignoresSafeArea()

                if hobbies.isEmpty {
                    VStack(spacing: Design.Spacing.md) {
                        Image(systemName: "square.dashed")
                            .font(.system(size: 36, weight: .light))
                            .foregroundStyle(Design.Colors.textTertiary.opacity(0.5))
                        Text("还没有添加技能")
                            .font(Design.Fonts.body())
                            .foregroundStyle(Design.Colors.textTertiary)
                        Text("先添加一个技能再来使用此组件")
                            .font(Design.Fonts.label(size: 13))
                            .foregroundStyle(Design.Colors.textTertiary)
                    }
                } else {
                    List {
                        ForEach(hobbies) { skill in
                            Button(action: {
                                if let pending = pendingSkillWidget {
                                    onSelect(pending.type, pending.size, skill.title)
                                } else {
                                    onCancel()
                                }
                            }) {
                                HStack(spacing: Design.Spacing.md) {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(skill.title)
                                            .font(Design.Fonts.cardTitle(size: 15))
                                            .foregroundStyle(Design.Colors.textPrimary)
                                        HStack(spacing: 4) {
                                            Image(systemName: skill.achievementTier.systemIcon)
                                                .font(.system(size: 10, weight: .medium))
                                                .foregroundStyle(Design.Colors.textTertiary)
                                            Text(skill.achievementTier.localizedName)
                                                .font(Design.Fonts.label(size: 11))
                                                .foregroundStyle(Design.Colors.textTertiary)
                                        }
                                    }

                                    Spacer()

                                    VStack(alignment: .trailing, spacing: 2) {
                                        Text(skill.cph.isInfinite ? "—" : "¥\(String(format: "%.1f", skill.cph))/h")
                                            .font(Design.Fonts.delta(size: 14))
                                            .foregroundStyle(Design.Colors.textPrimary)
                                            .monospacedDigit()
                                        if skill.isSessionActive {
                                            HStack(spacing: 3) {
                                                Circle()
                                                    .fill(Design.Colors.positive)
                                                    .frame(width: 5, height: 5)
                                                Text("计时中")
                                                    .font(Design.Fonts.label(size: 10))
                                                    .foregroundStyle(Design.Colors.positive)
                                            }
                                        }
                                    }

                                    Image(systemName: "chevron.right")
                                        .font(.system(size: 12, weight: .medium))
                                        .foregroundStyle(Design.Colors.textTertiary)
                                }
                                .padding(.vertical, 4)
                            }
                        }
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("取消") {
                        onCancel()
                    }
                    .foregroundStyle(Design.Colors.textSecondary)
                }
            }
        }
    }
}
