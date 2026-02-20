import SwiftUI
import SwiftData

/// 添加硬资产（器材）的表单
struct AddHardAssetView: View {
    @Bindable var hobby: Hobby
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
                                title: "月度额度已耗尽",
                                subtitle: "CPH 过高警告 · 仍可录入，但请谨慎",
                                color: Design.Colors.accent
                            )
                        } else if wouldExceedBudget {
                            warningBanner(
                                icon: "exclamationmark.triangle.fill",
                                title: "本次投入将超出月度额度",
                                subtitle: "剩余额度 ¥\(String(format: "%.0f", budget?.remaining ?? 0))，本次 ¥\(String(format: "%.0f", cost))",
                                color: Color(red: 230/255, green: 180/255, blue: 60/255)
                            )
                        }
                        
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
            .navigationTitle("添加器材")
            .navigationBarTitleDisplayMode(.inline)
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
        let newTotalCost = hobby.totalCost + cost
        let hours = hobby.totalHours
        let newCPH = hours > 0 ? newTotalCost / hours : Double.infinity
        
        return HStack(spacing: Design.Spacing.sm) {
            Image(systemName: "chart.line.uptrend.xyaxis")
                .foregroundStyle(Design.Colors.accent)
            VStack(alignment: .leading, spacing: 2) {
                Text("添加后 CPH 预估")
                    .font(Design.Fonts.label(size: 12))
                    .foregroundStyle(Design.Colors.textSecondary)
                Text(newCPH.isInfinite ? "¥—/h（需要先计时）" : "¥\(String(format: "%.1f", newCPH))/h")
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
    
    private func fieldLabel(_ text: String) -> some View {
        Text(text)
            .font(Design.Fonts.label())
            .foregroundStyle(Design.Colors.textSecondary)
    }
    
    // MARK: - Save
    
    private func save() {
        let asset = HardAsset(name: name.trimmingCharacters(in: .whitespaces), cost: cost)
        asset.hobby = hobby
        hobby.hardAssets.append(asset)
        
        // 扣减月度预算
        budget?.recordSpending(cost)
        
        HapticManager.sessionStart()
        dismiss()
    }
}
