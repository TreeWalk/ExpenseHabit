import SwiftUI
import SwiftData

// MARK: - Onboarding Flow

struct OnboardingView: View {
    @Environment(\.modelContext) private var modelContext
    @AppStorage("hasCompletedOnboarding") private var hasCompleted = false
    @Query(sort: \WidgetConfig.position) private var widgets: [WidgetConfig]
    
    @State private var currentPage = 0
    @State private var appeared = false
    
    // Budget step state
    @State private var budgetText: String = "5000"
    @State private var selectedPreset: Int? = 5000
    
    // Hobby step state
    @State private var hobbyName: String = ""
    @State private var hobbyEmoji: String = ""
    @State private var hobbyValue: Double = 5
    @State private var showEmojiPicker = false
    @FocusState private var hobbyNameFocused: Bool
    
    private let totalPages = 5
    private let budgetPresets = [1000, 3000, 5000, 10000]
    
    var body: some View {
        ZStack {
            Design.Colors.background
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Content area
                TabView(selection: $currentPage) {
                    welcomePage.tag(0)
                    featuresPage.tag(1)
                    budgetPage.tag(2)
                    hobbyPage.tag(3)
                    completePage.tag(4)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.spring(response: 0.5, dampingFraction: 0.85), value: currentPage)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.6)) {
                appeared = true
            }
        }
    }
    
    // MARK: - Page Dots
    
    private func pageDots(current: Int) -> some View {
        HStack(spacing: 8) {
            ForEach(0..<totalPages, id: \.self) { index in
                Circle()
                    .fill(index == current ? Design.Colors.accent : Design.Colors.dotInactive)
                    .frame(width: index == current ? 8 : 6, height: index == current ? 8 : 6)
                    .animation(.spring(response: 0.3), value: current)
            }
        }
        .padding(.vertical, Design.Spacing.md)
    }
    
    // MARK: - Welcome Page
    
    private var welcomePage: some View {
        VStack(spacing: Design.Spacing.xl) {
            Spacer()
            
            Image("Logo")
                .resizable()
                .scaledToFit()
                .frame(width: 120, height: 120)
                .clipShape(RoundedRectangle(cornerRadius: 24))
                .shadow(color: Color.black.opacity(0.1), radius: 15, x: 0, y: 8)
                .opacity(appeared ? 1 : 0)
                .offset(y: appeared ? 0 : 20)
            
            VStack(spacing: Design.Spacing.md) {
                Text("SkillCost")
                    .font(.system(size: 36, weight: .bold, design: .rounded))
                    .foregroundStyle(Design.Colors.textPrimary)
                
                Text(String(localized: "量化热爱，理性消费", bundle: AppLocale.bundle))
                    .font(Design.Fonts.body(size: 18))
                    .foregroundStyle(Design.Colors.textSecondary)
            }
            
            Text(String(localized: "追踪你的爱好投入，用 CPH（每小时成本）衡量每一份热爱的价值", bundle: AppLocale.bundle))
                .font(Design.Fonts.body(size: 15))
                .foregroundStyle(Design.Colors.textTertiary)
                .multilineTextAlignment(.center)
                .lineSpacing(4)
                .frame(maxWidth: 320)
            
            Spacer()
            
            pageDots(current: 0)
            
            primaryButton(String(localized: "开始体验", bundle: AppLocale.bundle)) {
                withAnimation { currentPage = 1 }
            }
            .padding(.bottom, 40)
        }
        .padding(.horizontal, Design.Spacing.lg)
    }
    
    // MARK: - Features Page
    
    private var featuresPage: some View {
        VStack(spacing: Design.Spacing.lg) {
            Spacer().frame(height: 60)
            
            Text(String(localized: "核心功能", bundle: AppLocale.bundle))
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .foregroundStyle(Design.Colors.textPrimary)
            
            Text(String(localized: "三大维度，全面掌控", bundle: AppLocale.bundle))
                .font(Design.Fonts.body(size: 16))
                .foregroundStyle(Design.Colors.textSecondary)
            
            VStack(spacing: Design.Spacing.md) {
                featureCard(
                    title: String(localized: "CPH · 每小时成本", bundle: AppLocale.bundle),
                    description: String(localized: "花了多少钱 ÷ 玩了多少小时 = CPH，数值越低，说明这个爱好越「划算」", bundle: AppLocale.bundle)
                )
                
                featureCard(
                    title: String(localized: "计时练习", bundle: AppLocale.bundle),
                    description: String(localized: "一键开始计时，记录每次练习时长，支持灵动岛实时显示，随时暂停和恢复", bundle: AppLocale.bundle)
                )
                
                featureCard(
                    title: String(localized: "月度预算", bundle: AppLocale.bundle),
                    description: String(localized: "设定每月消费上限，红绿灯直观监控预算状态，帮你控制消费节奏", bundle: AppLocale.bundle)
                )
            }
            .padding(.horizontal, 4)
            
            Spacer()
            
            pageDots(current: 1)
            
            primaryButton(String(localized: "继续", bundle: AppLocale.bundle)) {
                withAnimation { currentPage = 2 }
            }
            .padding(.bottom, 40)
        }
        .padding(.horizontal, Design.Spacing.lg)
    }
    
    // MARK: - Budget Page
    
    private var budgetPage: some View {
        VStack(spacing: Design.Spacing.lg) {
            Spacer().frame(height: 60)
            
            Text(String(localized: "设置月度预算", bundle: AppLocale.bundle))
                .font(.system(size: 26, weight: .bold, design: .rounded))
                .foregroundStyle(Design.Colors.textPrimary)
            
            Text(String(localized: "每月打算在爱好上投入多少？", bundle: AppLocale.bundle))
                .font(Design.Fonts.body(size: 15))
                .foregroundStyle(Design.Colors.textSecondary)
            
            // Budget input
            HStack(spacing: 4) {
                Text("¥")
                    .font(.system(size: 28, weight: .semibold))
                    .foregroundStyle(Design.Colors.accent)
                TextField("5,000", text: $budgetText)
                    .font(.system(size: 32, weight: .semibold, design: .monospaced))
                    .foregroundStyle(Design.Colors.textPrimary)
                    .keyboardType(.numberPad)
            }
            .padding(Design.Spacing.md)
            .background(Design.Colors.cardElevated)
            .clipShape(RoundedRectangle(cornerRadius: Design.Radius.md))
            .overlay(
                RoundedRectangle(cornerRadius: Design.Radius.md)
                    .stroke(Design.Colors.cardBorder, lineWidth: 1)
            )
            
            // Presets
            HStack(spacing: Design.Spacing.sm) {
                ForEach(budgetPresets, id: \.self) { preset in
                    Button {
                        budgetText = "\(preset)"
                        selectedPreset = preset
                    } label: {
                        Text("¥\(preset.formatted())")
                            .font(Design.Fonts.label(size: 13))
                            .foregroundStyle(selectedPreset == preset ? Design.Colors.card : Design.Colors.textSecondary)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(selectedPreset == preset ? Design.Colors.accent : Design.Colors.cardElevated)
                            .clipShape(RoundedRectangle(cornerRadius: Design.Radius.sm))
                            .overlay(
                                RoundedRectangle(cornerRadius: Design.Radius.sm)
                                    .stroke(Design.Colors.cardBorder, lineWidth: selectedPreset == preset ? 0 : 0.5)
                            )
                    }
                    .appleButtonStyle()
                }
            }
            
            Text(String(localized: "超出额度后将显示红色警告，帮你理性消费", bundle: AppLocale.bundle))
                .font(Design.Fonts.label(size: 12))
                .foregroundStyle(Design.Colors.textTertiary)
                .multilineTextAlignment(.center)
            
            Spacer()
            
            pageDots(current: 2)
            
            primaryButton(String(localized: "确认预算", bundle: AppLocale.bundle)) {
                saveBudget()
                withAnimation { currentPage = 3 }
            }
            
            Button {
                withAnimation { currentPage = 3 }
            } label: {
                Text(String(localized: "跳过，稍后设置", bundle: AppLocale.bundle))
                    .font(Design.Fonts.body(size: 14))
                    .foregroundStyle(Design.Colors.textTertiary)
            }
            .appleButtonStyle()
            .padding(.bottom, 40)
        }
        .padding(.horizontal, Design.Spacing.lg)
    }
    
    // MARK: - Hobby Page
    
    private var hobbyPage: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: Design.Spacing.lg) {
                Spacer().frame(height: 60)
                
                Text(String(localized: "添加你的第一个爱好", bundle: AppLocale.bundle))
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundStyle(Design.Colors.textPrimary)
                
                Text(String(localized: "选个表情，给你的爱好起个名字", bundle: AppLocale.bundle))
                    .font(Design.Fonts.body(size: 15))
                    .foregroundStyle(Design.Colors.textSecondary)
                
                // Emoji picker button
                Button { showEmojiPicker = true } label: {
                    VStack(spacing: Design.Spacing.sm) {
                        AnimatedEmojiView(
                            emoji: hobbyEmoji.isEmpty ? Hobby.defaultEmoji : hobbyEmoji,
                            size: 48,
                            isAnimating: false
                        )
                        .frame(width: 72, height: 72)
                        .background(Design.Colors.cardElevated)
                        .clipShape(RoundedRectangle(cornerRadius: Design.Radius.md))
                        .overlay(
                            RoundedRectangle(cornerRadius: Design.Radius.md)
                                .stroke(Design.Colors.cardBorder, lineWidth: 1)
                        )
                        
                        Text(String(localized: "点击更换表情", bundle: AppLocale.bundle))
                            .font(Design.Fonts.label(size: 12))
                            .foregroundStyle(Design.Colors.accent)
                    }
                }
                .appleButtonStyle()
                .sheet(isPresented: $showEmojiPicker) {
                    AnimatedEmojiPicker(selectedEmoji: $hobbyEmoji)
                        .presentationDetents([.large])
                        .presentationDragIndicator(.visible)
                }
                
                // Hobby name input
                VStack(alignment: .leading, spacing: Design.Spacing.sm) {
                    Text(String(localized: "爱好名称", bundle: AppLocale.bundle))
                        .font(Design.Fonts.label())
                        .foregroundStyle(Design.Colors.textSecondary)
                    
                    TextField(String(localized: "例如：吉他、摄影、滑雪", bundle: AppLocale.bundle), text: $hobbyName)
                        .textFieldStyle(.plain)
                        .font(Design.Fonts.body(size: 17))
                        .padding(Design.Spacing.md)
                        .background(Design.Colors.cardElevated)
                        .clipShape(RoundedRectangle(cornerRadius: Design.Radius.sm))
                        .overlay(
                            RoundedRectangle(cornerRadius: Design.Radius.sm)
                                .stroke(Design.Colors.cardBorder, lineWidth: 1)
                        )
                        .focused($hobbyNameFocused)
                        .submitLabel(.done)
                        .onSubmit { hobbyNameFocused = false }
                }
                
                // Expectation slider
                VStack(alignment: .leading, spacing: Design.Spacing.sm) {
                    Text(String(localized: "初始期待值", bundle: AppLocale.bundle))
                        .font(Design.Fonts.label())
                        .foregroundStyle(Design.Colors.textSecondary)
                    
                    EnjoymentSliderView(score: $hobbyValue)
                }
                
                pageDots(current: 3)
                
                primaryButton(String(localized: "添加爱好", bundle: AppLocale.bundle)) {
                    hobbyNameFocused = false
                    saveHobby()
                    withAnimation { currentPage = 4 }
                }
                .opacity(hobbyName.trimmingCharacters(in: .whitespaces).isEmpty ? 0.5 : 1)
                .disabled(hobbyName.trimmingCharacters(in: .whitespaces).isEmpty)
                
                Button {
                    hobbyNameFocused = false
                    withAnimation { currentPage = 4 }
                } label: {
                    Text(String(localized: "跳过，稍后添加", bundle: AppLocale.bundle))
                        .font(Design.Fonts.body(size: 14))
                        .foregroundStyle(Design.Colors.textTertiary)
                }
                .appleButtonStyle()
                .padding(.bottom, 40)
            }
            .padding(.horizontal, Design.Spacing.lg)
        }
        .scrollDismissesKeyboard(.interactively)
        .onTapGesture { hobbyNameFocused = false }
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button(String(localized: "完成", bundle: AppLocale.bundle)) {
                    hobbyNameFocused = false
                }
                .fontWeight(.semibold)
                .foregroundStyle(Design.Colors.accent)
            }
        }
    }
    
    // MARK: - Complete Page
    
    private var completePage: some View {
        VStack(spacing: Design.Spacing.xl) {
            Spacer()
            
            Image("Logo")
                .resizable()
                .scaledToFit()
                .frame(width: 80, height: 80)
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .shadow(color: Color.black.opacity(0.1), radius: 10, x: 0, y: 5)
            
            VStack(spacing: Design.Spacing.md) {
                Text(String(localized: "一切就绪！", bundle: AppLocale.bundle))
                    .font(.system(size: 30, weight: .bold, design: .rounded))
                    .foregroundStyle(Design.Colors.positive)
                
                Text(String(localized: "开始追踪你的热爱之旅", bundle: AppLocale.bundle))
                    .font(Design.Fonts.body(size: 16))
                    .foregroundStyle(Design.Colors.textSecondary)
            }
            
            // Tips card
            VStack(alignment: .leading, spacing: Design.Spacing.md) {
                tipRow(icon: "📝", text: String(localized: "记录器材花费，跟踪投入成本", bundle: AppLocale.bundle))
                tipRow(icon: "⏱️", text: String(localized: "开始计时练习，积累练习时长", bundle: AppLocale.bundle))
                tipRow(icon: "📉", text: String(localized: "练得越多，CPH 越低，越「划算」", bundle: AppLocale.bundle))
            }
            .padding(Design.Spacing.lg)
            .background(Design.Colors.cardElevated)
            .clipShape(RoundedRectangle(cornerRadius: Design.Radius.lg))
            .overlay(
                RoundedRectangle(cornerRadius: Design.Radius.lg)
                    .stroke(Design.Colors.cardBorder, lineWidth: 0.5)
            )
            
            Spacer()
            
            pageDots(current: 4)
            
            // Final button — positive color
            Button {
                completeOnboarding()
            } label: {
                Text(String(localized: "开始使用 🚀", bundle: AppLocale.bundle))
                    .font(.system(size: 17, weight: .semibold, design: .rounded))
                    .foregroundStyle(Design.Colors.card)
                    .frame(maxWidth: .infinity)
                    .frame(height: 52)
                    .background(Design.Colors.positive)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
            }
            .appleButtonStyle()
            .padding(.bottom, 40)
        }
        .padding(.horizontal, Design.Spacing.lg)
    }
    
    // MARK: - Shared Components
    
    private func primaryButton(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 17, weight: .semibold, design: .rounded))
                .foregroundStyle(Design.Colors.card)
                .frame(maxWidth: .infinity)
                .frame(height: 52)
                .background(Design.Colors.accent)
                .clipShape(RoundedRectangle(cornerRadius: 14))
        }
        .appleButtonStyle()
    }
    
    private func featureCard(title: String, description: String) -> some View {
        VStack(alignment: .leading, spacing: Design.Spacing.sm) {
            Text(title)
                .font(Design.Fonts.cardTitle())
                .foregroundStyle(Design.Colors.textPrimary)
            Text(description)
                .font(Design.Fonts.label(size: 13))
                .foregroundStyle(Design.Colors.textSecondary)
                .lineSpacing(3)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Design.Spacing.md)
        .background(Design.Colors.cardElevated)
        .clipShape(RoundedRectangle(cornerRadius: Design.Radius.md))
        .overlay(
            RoundedRectangle(cornerRadius: Design.Radius.md)
                .stroke(Design.Colors.cardBorder, lineWidth: 0.5)
        )
    }
    
    private func tipRow(icon: String, text: String) -> some View {
        HStack(spacing: Design.Spacing.md) {
            Text(icon)
                .font(.system(size: 20))
            Text(text)
                .font(Design.Fonts.body(size: 14))
                .foregroundStyle(Design.Colors.textSecondary)
        }
    }
    
    // MARK: - Actions
    
    private func saveBudget() {
        guard let amount = Double(budgetText), amount > 0 else { return }
        let budget = BudgetSettings(monthlyBudget: amount)
        modelContext.insert(budget)
        try? modelContext.save()
        HapticManager.selectionChanged()
    }
    
    private func saveHobby() {
        let trimmed = hobbyName.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }
        
        let hobby = Hobby(
            title: trimmed,
            emoji: hobbyEmoji,
            valueIndex: Int(hobbyValue)
        )
        modelContext.insert(hobby)
        
        // Bootstrap default widgets if empty
        if widgets.isEmpty {
            for widget in WidgetConfig.defaultWidgets() {
                modelContext.insert(widget)
            }
        }
        
        try? modelContext.save()
        HapticManager.sessionStart()
    }
    
    private func completeOnboarding() {
        HapticManager.sessionStart()
        withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
            hasCompleted = true
        }
    }
}
