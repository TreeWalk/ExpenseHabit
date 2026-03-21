import SwiftUI
import SwiftData

/// 添加硬资产（器材）的表单
struct AddHardAssetView: View {
    @Bindable var skill: Hobby
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query private var budgetList: [BudgetSettings]
    
    @State private var name: String = ""
    @State private var costText: String = ""
    @FocusState private var isFocused: Bool
    
    private var budget: BudgetSettings? {
        budgetList.first
    }
    
    private var cost: Double {
        Double(costText) ?? 0
    }
    
    private var isOverBudget: Bool {
        guard let budget = budget else { return false }
        return !budget.isHealthy
    }
    
    private var wouldExceedBudget: Bool {
        guard let budget = budget else { return false }
        return budget.remaining < cost && cost > 0
    }
    
    private var isValid: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty && cost > 0
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                Design.Colors.background
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: Design.Spacing.lg) {
                        // 预算警告
                        if isOverBudget {
                            warningBanner(
                                icon: "exclamationmark.octagon.fill",
                                title: AppLocale.text(zhHans: "月度额度已耗尽", en: "Monthly budget depleted"),
                                subtitle: AppLocale.text(zhHans: "CPH 过高警告 · 仍可录入，但请谨慎", en: "High CPH warning · You can still record it, but please be cautious"),
                                color: Design.Colors.accent
                            )
                        } else if wouldExceedBudget {
                            warningBanner(
                                icon: "exclamationmark.triangle.fill",
                                title: AppLocale.text(zhHans: "本次费用将超出月度额度", en: "This purchase exceeds your monthly budget"),
                                subtitle: AppLocale.text(
                                    zhHans: "剩余额度 ¥\(String(format: "%.0f", budget?.remaining ?? 0))，本次 ¥\(String(format: "%.0f", cost))",
                                    en: "Remaining ¥\(String(format: "%.0f", budget?.remaining ?? 0)), this entry ¥\(String(format: "%.0f", cost))"
                                ),
                                color: Color(red: 230/255, green: 180/255, blue: 60/255)
                            )
                        }
                        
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
                        
                        // 名称
                        VStack(alignment: .leading, spacing: Design.Spacing.sm) {
                            fieldLabel("器材名称")
                            TextField("例如：Sony A7R5、镜头、三脚架", text: $name)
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
                        
                        // 金额
                        VStack(alignment: .leading, spacing: Design.Spacing.sm) {
                            fieldLabel("购买金额 (¥)")
                            TextField("0", text: $costText)
                                .textFieldStyle(.plain)
                                .keyboardType(.decimalPad)
                                .focused($isFocused)
                                .font(Design.Fonts.delta(size: 24))
                                .padding(Design.Spacing.md)
                                .background(Design.Colors.card)
                                .clipShape(RoundedRectangle(cornerRadius: Design.Radius.sm))
                                .overlay(
                                    RoundedRectangle(cornerRadius: Design.Radius.sm)
                                        .stroke(Design.Colors.cardBorder, lineWidth: 1)
                                )
                        }
                        
                        // CPH 预估
                        if cost > 0 {
                            cphPreview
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
                        .foregroundStyle(isValid ? Design.Colors.accent : Design.Colors.textTertiary)
                        .disabled(!isValid)
                        .fontWeight(.semibold)
                        .appleButtonStyle()
                }
                
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("完成") {
                        isFocused = false
                    }
                    .fontWeight(.semibold)
                    .foregroundStyle(Design.Colors.accent)
                    .appleButtonStyle()
                }
            }
        }
    }
    
    // MARK: - Components
    
    private var cphPreview: some View {
        let newTotalCost = skill.totalCost + cost
        let hours = skill.totalHours
        let effectiveHours = max(Hobby.cphDataCollectionHours, max(0, hours))
        let newCPH = effectiveHours > 0 ? newTotalCost / effectiveHours : 0
        
        return HStack(spacing: Design.Spacing.sm) {
            Image(systemName: "chart.line.uptrend.xyaxis")
                .foregroundStyle(Design.Colors.accent)
            VStack(alignment: .leading, spacing: 2) {
                Text("添加后 CPH 预估")
                    .font(Design.Fonts.label(size: 12))
                    .foregroundStyle(Design.Colors.textSecondary)
                Text("¥\(String(format: "%.1f", newCPH))/h")
                    .font(Design.Fonts.delta(size: 16))
                    .foregroundStyle(Design.Colors.textPrimary)
                    .monospacedDigit()
            }
            Spacer()
        }
        .padding(Design.Spacing.md)
        .background(Design.Colors.accent.opacity(0.06))
        .clipShape(RoundedRectangle(cornerRadius: Design.Radius.sm))
    }
    
    private func warningBanner(icon: String, title: String, subtitle: String, color: Color) -> some View {
        HStack(spacing: Design.Spacing.sm) {
            Image(systemName: icon)
                .foregroundStyle(color)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(Design.Fonts.cardTitle(size: 14))
                    .foregroundStyle(color)
                Text(subtitle)
                    .font(Design.Fonts.label(size: 11))
                    .foregroundStyle(Design.Colors.textSecondary)
            }
            Spacer()
        }
        .padding(Design.Spacing.md)
        .background(color.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: Design.Radius.sm))
    }
    
    private func fieldLabel(_ text: LocalizedStringKey) -> some View {
        Text(text)
            .font(Design.Fonts.label())
            .foregroundStyle(Design.Colors.textSecondary)
    }
    
    // MARK: - Save
    
    private func save() {
        let asset = HardAsset(name: name.trimmingCharacters(in: .whitespaces), cost: cost)
        asset.skill = skill
        skill.hardAssets.append(asset)
        
        // 扣减月度预算
        budget?.recordSpending(cost)
        
        HapticManager.sessionStart()
        dismiss()
    }
}
