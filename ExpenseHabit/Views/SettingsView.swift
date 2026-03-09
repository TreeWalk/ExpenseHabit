import SwiftUI
import SwiftData

/// Settings view for configuring monthly budget threshold
struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var budgetList: [BudgetSettings]
    @AppStorage("appLanguage") private var appLanguage: String = ""
    @AppStorage(AppSettings.liveActivityEnabledKey) private var liveActivityEnabled: Bool = true
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    
    private var budget: BudgetSettings {
        if let existing = budgetList.first {
            return existing
        }
        let newBudget = BudgetSettings()
        modelContext.insert(newBudget)
        return newBudget
    }
    
    @State private var budgetText: String = ""
    @State private var isEditing = false
    
    @FocusState private var isFocused: Bool
    
    var body: some View {
        ZStack {
            Design.Colors.background
                .ignoresSafeArea()
                .contentShape(Rectangle())
                .onTapGesture {
                    isFocused = false
                }
            
            ScrollView {
                VStack(spacing: Design.Spacing.lg) {
                    // Premium Banner
                    premiumBannerCard
                    
                    // Budget Status Card
                    budgetStatusCard
                    
                    // Budget Configuration
                    budgetConfigCard
                    
                    // Theme Switcher
                    themeCard
                    
                    // Monthly Stats
                    monthlyStatsCard
                    
                    // Language
                    languageCard

                    // Dynamic Island / Live Activity
                    liveActivityCard
                    
                    // About
                    aboutCard
                }
                .padding(Design.Spacing.md)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .toolbar {
            if isFocused {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("完成") {
                        HapticManager.buttonTapped()
                        isFocused = false
                    }
                    .fontWeight(.semibold)
                }
            }
            
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("完成") {
                    HapticManager.buttonTapped()
                    isFocused = false
                }
                .fontWeight(.semibold)
                .foregroundStyle(Design.Colors.accent)
            }
        }
        .onAppear {
            budgetText = String(format: "%.0f", budget.monthlyBudget)
        }
    }
    
    // MARK: - Premium Banner Card
    
    private var premiumBannerCard: some View {
        HStack(spacing: Design.Spacing.md) {
            VStack(alignment: .leading, spacing: 4) {
                Text("SkillCost Pro")
                    .font(Design.Fonts.cardTitle(size: 20))
                    .foregroundStyle(.white)
                Text("Unlock all features & analytics.")
                    .font(Design.Fonts.label(size: 13))
                    .foregroundStyle(.white.opacity(0.8))
            }
            Spacer()
            Image("Logo")
                .resizable()
                .scaledToFit()
                .frame(width: 44, height: 44)
                .background(Circle().fill(Color.white.opacity(0.15)))
                .clipShape(Circle())
        }
        .padding(Design.Spacing.lg)
        .background(
            RoundedRectangle(cornerRadius: Design.Radius.lg)
                .fill(
                    LinearGradient(
                        colors: [Color(red: 44/255, green: 44/255, blue: 46/255), Color(red: 28/255, green: 28/255, blue: 30/255)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        )
        .shadow(color: Color.black.opacity(0.15), radius: 10, x: 0, y: 5)
    }
    
    // MARK: - Budget Status Card
    
    private var budgetStatusCard: some View {
        VStack(spacing: Design.Spacing.md) {
            // Traffic Light
            HStack(spacing: Design.Spacing.md) {
                TrafficLightView(status: budget.trafficLight, size: 16)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(budget.statusMessage)
                        .font(Design.Fonts.cardTitle(size: 15))
                        .foregroundStyle(trafficLightColor)
                    
                    Text("月度额度: ¥\(String(format: "%.0f", budget.monthlyBudget))")
                        .font(Design.Fonts.label(size: 12))
                        .foregroundStyle(Design.Colors.textSecondary)
                }
                
                Spacer()
            }
            
            // Progress Bar
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Design.Colors.dotInactive)
                        .frame(height: 6)
                    
                    RoundedRectangle(cornerRadius: 4)
                        .fill(trafficLightColor)
                        .frame(width: min(geo.size.width * budget.usageRatio, geo.size.width), height: 6)
                        .animation(.spring(response: 0.5, dampingFraction: 0.7), value: budget.usageRatio)
                }
            }
            .frame(height: 6)
            
            // Remaining
            HStack {
                Text("已花费 ¥\(String(format: "%.0f", budget.currentMonthSpent))")
                    .font(Design.Fonts.label(size: 12))
                    .foregroundStyle(Design.Colors.textSecondary)
                Spacer()
                Text("剩余 ¥\(String(format: "%.0f", budget.remaining))")
                    .font(Design.Fonts.label(size: 12))
                    .foregroundStyle(budget.isHealthy ? Design.Colors.positive : Design.Colors.accent)
            }
        }
        .bentoCard()
    }
    
    // MARK: - Budget Config Card
    
    private var budgetConfigCard: some View {
        VStack(alignment: .leading, spacing: Design.Spacing.md) {
            Text("月度溢价额度")
                .font(Design.Fonts.label())
                .foregroundStyle(Design.Colors.textSecondary)
            
            HStack(spacing: Design.Spacing.sm) {
                Text("¥")
                    .font(Design.Fonts.delta(size: 20))
                    .foregroundStyle(Design.Colors.textSecondary)
                
                TextField("5000", text: $budgetText)
                    .textFieldStyle(.plain)
                    .keyboardType(.decimalPad)
                    .focused($isFocused)
                    .font(Design.Fonts.delta(size: 24))
                    .foregroundStyle(Design.Colors.textPrimary)
                    .onChange(of: budgetText) { _, newValue in
                        if let value = Double(newValue), value > 0 {
                            budget.monthlyBudget = value
                        }
                    }
            }
            .padding(Design.Spacing.md)
            .background(Design.Colors.background)
            .clipShape(RoundedRectangle(cornerRadius: Design.Radius.sm))
            
            Text("超出额度后将显示红色警告，并在录入时提醒")
                .font(Design.Fonts.label(size: 11))
                .foregroundStyle(Design.Colors.textTertiary)
        }
        .bentoCard()
    }

    // MARK: - Theme Card
    
    private var themeCard: some View {
        VStack(alignment: .leading, spacing: Design.Spacing.md) {
            Text(String(localized: "主题色", bundle: AppLocale.bundle))
                .font(Design.Fonts.label())
                .foregroundStyle(Design.Colors.textSecondary)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: Design.Spacing.sm) {
                    ForEach(ColorTheme.allThemes) { theme in
                        themeButton(theme: theme)
                    }
                }
                .padding(.horizontal, 2)
                .padding(.vertical, 2)
            }
        }
        .bentoCard()
    }
    
    private func themeButton(theme: ColorTheme) -> some View {
        let isSelected = ThemeManager.shared.selectedThemeId == theme.id
        
        return Button(action: {
            HapticManager.selectionChanged()
            withAnimation(.spring(response: 0.4, dampingFraction: 0.75)) {
                ThemeManager.shared.setTheme(theme)
            }
        }) {
            VStack(spacing: 8) {
                // Color preview circle
                ZStack {
                    // Background color circle
                    Circle()
                        .fill(theme.background)
                        .frame(width: 44, height: 44)
                        .overlay(
                            Circle()
                                .stroke(theme.cardBorder, lineWidth: 1)
                        )
                    
                    // Accent dot
                    Circle()
                        .fill(theme.accent)
                        .frame(width: 16, height: 16)
                    
                    // Selection checkmark
                    if isSelected {
                        Circle()
                            .stroke(theme.accent, lineWidth: 2.5)
                            .frame(width: 52, height: 52)
                    }
                }
                .frame(width: 56, height: 56)
                
                // Theme name
                Text(theme.name)
                    .font(Design.Fonts.label(size: 11))
                    .foregroundStyle(isSelected ? Design.Colors.textPrimary : Design.Colors.textTertiary)
                    .lineLimit(1)
            }
            .frame(width: 68)
            .padding(.vertical, Design.Spacing.sm)
            .background(
                RoundedRectangle(cornerRadius: Design.Radius.sm)
                    .fill(isSelected ? Design.Colors.accent.opacity(0.08) : .clear)
            )
            .overlay(
                RoundedRectangle(cornerRadius: Design.Radius.sm)
                    .stroke(isSelected ? Design.Colors.accent.opacity(0.3) : .clear, lineWidth: 1)
            )
        }
        .appleButtonStyle()
    }
    
    // MARK: - Live Activity Card

    private var liveActivityCard: some View {
        VStack(alignment: .leading, spacing: Design.Spacing.md) {
            Text("灵动岛显示")
                .font(Design.Fonts.label())
                .foregroundStyle(Design.Colors.textSecondary)

            Toggle(isOn: $liveActivityEnabled) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("显示进行中的技能")
                        .font(Design.Fonts.body(size: 15))
                        .foregroundStyle(Design.Colors.textPrimary)
                    Text("关闭后，将不再显示在灵动岛和锁屏实时活动")
                        .font(Design.Fonts.label(size: 11))
                        .foregroundStyle(Design.Colors.textTertiary)
                }
            }
            .tint(Design.Colors.accent)
            .onChange(of: liveActivityEnabled) { _, isEnabled in
                HapticManager.selectionChanged()
                if !isEnabled {
                    LiveActivityManager.shared.cleanupStaleActivities()
                }
            }
        }
        .bentoCard()
    }

    
    // MARK: - Monthly Stats
    
    private var monthlyStatsCard: some View {
        VStack(alignment: .leading, spacing: Design.Spacing.sm) {
            Text("本月统计")
                .font(Design.Fonts.label())
                .foregroundStyle(Design.Colors.textSecondary)
            
            HStack(spacing: Design.Spacing.md) {
                statItem(
                    label: "费用额度",
                    value: "\(Int(budget.usageRatio * 100))%",
                    color: trafficLightColor
                )
                
                Divider().frame(height: 40)
                
                statItem(
                    label: "已花费",
                    value: "¥\(String(format: "%.0f", budget.currentMonthSpent))",
                    color: Design.Colors.textPrimary
                )
                
                Divider().frame(height: 40)
                
                statItem(
                    label: "剩余",
                    value: "¥\(String(format: "%.0f", budget.remaining))",
                    color: budget.isHealthy ? Design.Colors.positive : Design.Colors.accent
                )
            }
        }
        .bentoCard()
    }
    
    private func statItem(label: LocalizedStringKey, value: String, color: Color) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(Design.Fonts.delta(size: 16))
                .foregroundStyle(color)
                .monospacedDigit()
            Text(label)
                .font(Design.Fonts.label(size: 11))
                .foregroundStyle(Design.Colors.textTertiary)
        }
        .frame(maxWidth: .infinity)
    }
    
    // MARK: - Language Card
    
    private var languageCard: some View {
        VStack(alignment: .leading, spacing: Design.Spacing.md) {
            Text("语言")
                .font(Design.Fonts.label())
                .foregroundStyle(Design.Colors.textSecondary)
            
            HStack(spacing: Design.Spacing.sm) {
                languageButton(
                    label: String(localized: "跟随系统", bundle: AppLocale.bundle),
                    subtitle: "",
                    value: ""
                )
                languageButton(
                    label: "中文",
                    subtitle: "",
                    value: "zh-Hans"
                )
                languageButton(
                    label: "English",
                    subtitle: "",
                    value: "en"
                )
            }
        }
        .bentoCard()
    }
    
    private func languageButton(label: String, subtitle: String, value: String) -> some View {
        Button(action: { 
            HapticManager.selectionChanged()
            appLanguage = value 
        }) {
            VStack(spacing: 4) {
                Text(label)
                    .font(Design.Fonts.cardTitle(size: 14))
                    .foregroundStyle(appLanguage == value ? Design.Colors.textPrimary : Design.Colors.textTertiary)
                if !subtitle.isEmpty {
                    Text(subtitle)
                        .font(Design.Fonts.label(size: 10))
                        .foregroundStyle(appLanguage == value ? Design.Colors.textSecondary : Design.Colors.textTertiary.opacity(0.6))
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, Design.Spacing.md)
            .background(
                RoundedRectangle(cornerRadius: Design.Radius.sm)
                    .fill(appLanguage == value ? Design.Colors.accent.opacity(0.1) : Design.Colors.background)
            )
            .overlay(
                RoundedRectangle(cornerRadius: Design.Radius.sm)
                    .stroke(appLanguage == value ? Design.Colors.accent.opacity(0.4) : Design.Colors.cardBorder.opacity(0.3), lineWidth: appLanguage == value ? 1.5 : 0.5)
            )
        }
        .appleButtonStyle()
    }
    
    // MARK: - About
    
    private var aboutCard: some View {
        VStack(alignment: .leading, spacing: Design.Spacing.sm) {
            Text("关于")
                .font(Design.Fonts.label())
                .foregroundStyle(Design.Colors.textSecondary)
            
            HStack(spacing: Design.Spacing.md) {
                Image("LogoMono")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 40, height: 40)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("SkillCost")
                        .font(Design.Fonts.cardTitle(size: 16))
                        .foregroundStyle(Design.Colors.textPrimary)
                    Text("v1.0")
                        .font(Design.Fonts.label(size: 12))
                        .foregroundStyle(Design.Colors.textTertiary)
                }
            }
            
            Text("算法 + 数据结构 = 热爱管理\n消除模糊，量化价值。")
                .font(Design.Fonts.label(size: 12))
                .foregroundStyle(Design.Colors.textTertiary)
            
            Divider()
                .padding(.vertical, Design.Spacing.xs)
            
            VStack(alignment: .leading, spacing: 6) {
                Text("CPH 计算规则")
                    .font(Design.Fonts.label(size: 11))
                    .foregroundStyle(Design.Colors.textSecondary)
                    .fontWeight(.medium)
                
                Text("CPH 使用真实数据计算：总成本 / 有效时长。")
                    .font(Design.Fonts.label(size: 11))
                    .foregroundStyle(Design.Colors.textTertiary)
                
                Text("不使用预设先验（例如 80×5h）。冷启动阶段仅做分母保护：时长不足 \(Int(Hobby.cphDataCollectionHours))h 时，按 \(Int(Hobby.cphDataCollectionHours))h 计算。")
                    .font(Design.Fonts.label(size: 11))
                    .foregroundStyle(Design.Colors.textTertiary)
                
                Text("超过 \(Int(Hobby.cphDataCollectionHours))h 后，直接按真实时长计算真实 CPH。")
                    .font(Design.Fonts.label(size: 11))
                    .foregroundStyle(Design.Colors.textTertiary)
            }
            
            Divider()
                .padding(.vertical, Design.Spacing.xs)
            
            Button(action: {
                HapticManager.selectionChanged()
                hasCompletedOnboarding = false
            }) {
                HStack(spacing: 4) {
                    Image(systemName: "arrow.counterclockwise")
                        .font(.system(size: 11))
                    Text("重发引导页 (测试)")
                }
                .font(Design.Fonts.label(size: 11))
                .foregroundStyle(Design.Colors.textSecondary)
            }
            .buttonStyle(.plain)
            
            // Noto Emoji Attribution (CC BY 4.0 required)
            VStack(alignment: .leading, spacing: 4) {
                Text("动态表情")
                    .font(Design.Fonts.label(size: 11))
                    .foregroundStyle(Design.Colors.textSecondary)
                    .fontWeight(.medium)
                Link(destination: URL(string: "https://googlefonts.github.io/noto-emoji-animation/")!) {
                    HStack(spacing: 4) {
                        Text("Noto Emoji Animation by Google")
                            .font(Design.Fonts.label(size: 11))
                            .foregroundStyle(Design.Colors.accent)
                        Image(systemName: "arrow.up.right")
                            .font(.system(size: 9))
                            .foregroundStyle(Design.Colors.accent)
                    }
                }
                Text("Licensed under CC BY 4.0")
                    .font(Design.Fonts.label(size: 10))
                    .foregroundStyle(Design.Colors.textTertiary)
            }
        }
        .bentoCard()
    }
    
    private var trafficLightColor: Color {
        switch budget.trafficLight {
        case .green: return Design.Colors.positive
        case .yellow: return Color(red: 230/255, green: 180/255, blue: 60/255)
        case .red: return Design.Colors.accent
        }
    }
}

// MARK: - Traffic Light Component

struct TrafficLightView: View {
    let status: TrafficLight
    let size: CGFloat
    
    var body: some View {
        HStack(spacing: size * 0.3) {
            Circle()
                .fill(status == .green ? Design.Colors.positive : Design.Colors.dotInactive)
                .frame(width: size, height: size)
            Circle()
                .fill(status == .yellow ? Color(red: 230/255, green: 180/255, blue: 60/255) : Design.Colors.dotInactive)
                .frame(width: size, height: size)
            Circle()
                .fill(status == .red ? Design.Colors.accent : Design.Colors.dotInactive)
                .frame(width: size, height: size)
        }
    }
}
