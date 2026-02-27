import SwiftUI
import SwiftData

/// 快捷记录 Widget — 一键快速记录费用
struct QuickRecordWidget: View {
    let size: WidgetSize
    @Query(sort: \Hobby.createdAt, order: .reverse) private var hobbies: [Hobby]
    
    @State private var showingRecordSheet = false
    
    /// Latest hard asset for display
    private var latestRecord: (name: String, cost: Double, date: Date)? {
        hobbies
            .flatMap { $0.hardAssets }
            .sorted { $0.purchaseDate > $1.purchaseDate }
            .first
            .map { (name: $0.name, cost: $0.cost, date: $0.purchaseDate) }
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
        Button(action: { showingRecordSheet = true }) {
            VStack(spacing: Design.Spacing.sm) {
                ZStack {
                    Circle()
                        .fill(Design.Colors.accent.opacity(0.1))
                        .frame(width: 44, height: 44)
                    Image(systemName: "square.and.pencil")
                        .font(.system(size: 20, weight: .medium))
                        .foregroundStyle(Design.Colors.accent)
                }
                
                Text("记录")
                    .font(Design.Fonts.label(size: 11))
                    .foregroundStyle(Design.Colors.textSecondary)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .buttonStyle(.plain)
        .sheet(isPresented: $showingRecordSheet) {
            QuickRecordSheet()
        }
    }
    
    // MARK: - Medium
    
    private var mediumView: some View {
        HStack(spacing: Design.Spacing.md) {
            // Record button
            Button(action: { showingRecordSheet = true }) {
                VStack(spacing: Design.Spacing.sm) {
                    ZStack {
                        Circle()
                            .fill(Design.Colors.accent.opacity(0.1))
                            .frame(width: 40, height: 40)
                        Image(systemName: "square.and.pencil")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundStyle(Design.Colors.accent)
                    }
                    Text("快捷记录")
                        .font(Design.Fonts.label(size: 11))
                        .foregroundStyle(Design.Colors.textSecondary)
                }
            }
            .buttonStyle(.plain)
            
            Divider()
            
            // Latest record
            VStack(alignment: .leading, spacing: Design.Spacing.xs) {
                Text("最近记录")
                    .font(Design.Fonts.label(size: 9))
                    .foregroundStyle(Design.Colors.textTertiary)
                
                if let record = latestRecord {
                    Text(record.name)
                        .font(Design.Fonts.body(size: 12))
                        .foregroundStyle(Design.Colors.textPrimary)
                        .lineLimit(1)
                    Text("¥\(String(format: "%.0f", record.cost))")
                        .font(Design.Fonts.delta(size: 14))
                        .foregroundStyle(Design.Colors.accent)
                        .monospacedDigit()
                } else {
                    Text("暂无记录")
                        .font(Design.Fonts.body(size: 12))
                        .foregroundStyle(Design.Colors.textTertiary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .sheet(isPresented: $showingRecordSheet) {
            QuickRecordSheet()
        }
    }
}

// MARK: - Quick Record Sheet

private struct QuickRecordSheet: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Hobby.createdAt, order: .reverse) private var hobbies: [Hobby]
    
    @State private var selectedSkill: Hobby?
    @State private var itemName = ""
    @State private var costText = ""
    
    var body: some View {
        NavigationStack {
            ZStack {
                Design.Colors.background
                    .ignoresSafeArea()
                
                VStack(spacing: Design.Spacing.lg) {
                    // Skill picker
                    VStack(alignment: .leading, spacing: Design.Spacing.sm) {
                        Text("选择技能")
                            .font(Design.Fonts.label(size: 13))
                            .foregroundStyle(Design.Colors.textSecondary)
                        
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: Design.Spacing.sm) {
                                ForEach(hobbies) { hobby in
                                    Button(action: { selectedSkill = hobby }) {
                                        Text(hobby.displayEmoji + " " + hobby.title)
                                            .font(Design.Fonts.label(size: 13))
                                            .foregroundStyle(
                                                selectedSkill?.id == hobby.id
                                                    ? Design.Colors.card
                                                    : Design.Colors.textPrimary
                                            )
                                            .padding(.horizontal, Design.Spacing.md)
                                            .padding(.vertical, Design.Spacing.sm)
                                            .background(
                                                selectedSkill?.id == hobby.id
                                                    ? Design.Colors.accent
                                                    : Design.Colors.card
                                            )
                                            .clipShape(RoundedRectangle(cornerRadius: Design.Radius.sm))
                                            .overlay(
                                                RoundedRectangle(cornerRadius: Design.Radius.sm)
                                                    .stroke(Design.Colors.cardBorder, lineWidth: 1)
                                            )
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                    }
                    
                    // Name field
                    VStack(alignment: .leading, spacing: Design.Spacing.sm) {
                        Text("物品名称")
                            .font(Design.Fonts.label(size: 13))
                            .foregroundStyle(Design.Colors.textSecondary)
                        TextField("例如：学习资料", text: $itemName)
                            .font(Design.Fonts.body())
                            .padding(Design.Spacing.md)
                            .background(Design.Colors.card)
                            .clipShape(RoundedRectangle(cornerRadius: Design.Radius.sm))
                            .overlay(
                                RoundedRectangle(cornerRadius: Design.Radius.sm)
                                    .stroke(Design.Colors.cardBorder, lineWidth: 1)
                            )
                    }
                    
                    // Cost field
                    VStack(alignment: .leading, spacing: Design.Spacing.sm) {
                        Text("金额")
                            .font(Design.Fonts.label(size: 13))
                            .foregroundStyle(Design.Colors.textSecondary)
                        HStack {
                            Text("¥")
                                .font(Design.Fonts.delta(size: 18))
                                .foregroundStyle(Design.Colors.textSecondary)
                            TextField("0", text: $costText)
                                .font(Design.Fonts.delta(size: 24))
                                .keyboardType(.decimalPad)
                        }
                        .padding(Design.Spacing.md)
                        .background(Design.Colors.card)
                        .clipShape(RoundedRectangle(cornerRadius: Design.Radius.sm))
                        .overlay(
                            RoundedRectangle(cornerRadius: Design.Radius.sm)
                                .stroke(Design.Colors.cardBorder, lineWidth: 1)
                        )
                    }
                    
                    Spacer()
                    
                    // Save button
                    Button(action: saveRecord) {
                        Text("保存")
                            .font(Design.Fonts.cardTitle(size: 16))
                            .foregroundStyle(Design.Colors.card)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, Design.Spacing.md)
                            .background(
                                canSave ? Design.Colors.accent : Design.Colors.dotInactive
                            )
                            .clipShape(RoundedRectangle(cornerRadius: Design.Radius.md))
                    }
                    .disabled(!canSave)
                    .buttonStyle(.plain)
                }
                .padding(Design.Spacing.lg)
            }
            .navigationTitle("快捷记录")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("取消") { dismiss() }
                        .foregroundStyle(Design.Colors.textSecondary)
                }
            }
        }
        .presentationDetents([.medium])
        .onAppear {
            if selectedSkill == nil {
                selectedSkill = hobbies.first
            }
        }
    }
    
    private var canSave: Bool {
        selectedSkill != nil && !itemName.isEmpty && (Double(costText) ?? 0) > 0
    }
    
    private func saveRecord() {
        guard let skill = selectedSkill,
              let cost = Double(costText), cost > 0 else { return }
        
        let asset = HardAsset(name: itemName, cost: cost)
        asset.skill = skill
        modelContext.insert(asset)
        try? modelContext.save()
        HapticManager.buttonTapped()
        dismiss()
    }
}
