import SwiftUI
import SwiftData

// MARK: - Environment Key: suppress background Lottie animations while a sheet is on screen
private struct SuppressBackgroundAnimationsKey: EnvironmentKey {
    static let defaultValue = false
}
extension EnvironmentValues {
    var suppressBackgroundAnimations: Bool {
        get { self[SuppressBackgroundAnimationsKey.self] }
        set { self[SuppressBackgroundAnimationsKey.self] = newValue }
    }
}

/// 技能列表 — Bento Grid 布局 + 预算红绿灯
struct SkillListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Hobby.createdAt, order: .reverse) private var hobbies: [Hobby]
    @Query private var budgetList: [BudgetSettings]
    
    @State private var showingAddSheet = false
    @State private var currentTime = Date()
    @State private var timer: Timer?
    @State private var skillToDelete: Hobby?
    
    // 增加：控制提示词是否显示 (Prompt)
    @AppStorage("hasSeenSkillListTip") private var hasSeenTip = false
    
    // 增加：空状态图标浮动动画
    @State private var isSparkleFloating = false
    
    private var budget: BudgetSettings? {
        budgetList.first
    }
    
    private var shouldTick: Bool {
        hobbies.contains(where: \.isSessionActive)
    }
    
    private let columns = [
        GridItem(.flexible(), spacing: Design.Spacing.sm),
        GridItem(.flexible(), spacing: Design.Spacing.sm)
    ]
    
    var body: some View {
        ZStack {
            Design.Colors.background
                .ignoresSafeArea()
            
            if hobbies.isEmpty {
                emptyState
            } else {
                ScrollView {
                    VStack(spacing: Design.Spacing.md) {
                        // 预算精美卡片
                        if let budget = budget {
                            budgetCard(budget)
                                .padding(.horizontal, Design.Spacing.md)
                                .padding(.top, Design.Spacing.xs)
                        }
                        
                        // 增加：气泡提示词 (Tooltip/Prompt)
                        if !hasSeenTip {
                            tipBanner
                                .padding(.horizontal, Design.Spacing.md)
                                .transition(.asymmetric(insertion: .scale.combined(with: .opacity), removal: .opacity))
                        }
                        
                        LazyVGrid(columns: columns, spacing: Design.Spacing.sm) {
                            ForEach(hobbies) { skill in
                                NavigationLink(destination: SkillDetailView(skill: skill)) {
                                    SkillCard(skill: skill, currentTime: currentTime)
                                }
                                .buttonStyle(.plain)
                                .contextMenu {
                                    Button(role: .destructive) {
                                        skillToDelete = skill
                                    } label: {
                                        Label("删除技能", systemImage: "trash")
                                    }
                                }
                                // 添加滚动视差与缩放动效 (iOS 17+)
                                .scrollTransitionIfAvailable()
                            }
                        }
                        .padding(.horizontal, Design.Spacing.md)
                        .padding(.bottom, Design.Spacing.md)
                    }
                }
                // 弹出 sheet 时暂停背景所有卡片的 Lottie 动画，减少 CPU/GPU 竞争
                .environment(\.suppressBackgroundAnimations, showingAddSheet)
            }
        }
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                HStack(spacing: 8) {
                    Image("LogoMono")
                        .resizable()
                        .renderingMode(.template)
                        .scaledToFit()
                        .frame(width: 24, height: 24)
                        .foregroundStyle(Design.Colors.textTertiary)
                    
                    Text("Skills")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundStyle(Design.Colors.textPrimary)
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button(action: { 
                    HapticManager.buttonTapped()
                    showingAddSheet = true 
                }) {
                    Image(systemName: "plus")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(Design.Colors.textPrimary)
                        .frame(width: 32, height: 32)
                        .background(.ultraThinMaterial)
                        .clipShape(Circle())
                        .shadow(color: .black.opacity(0.08), radius: 8, x: 0, y: 2)
                }
                .appleButtonStyle()
            }
        }
        .sheet(isPresented: $showingAddSheet) {
            AddSkillView()
        }
        .alert("确认删除", isPresented: Binding(
            get: { skillToDelete != nil },
            set: { if !$0 { skillToDelete = nil } }
        )) {
            Button("删除", role: .destructive) {
                if let skill = skillToDelete {
                    withAnimation {
                        modelContext.delete(skill)
                        try? modelContext.save()
                    }
                }
                skillToDelete = nil
            }
            Button("取消", role: .cancel) {
                skillToDelete = nil
            }
        } message: {
            if let skill = skillToDelete {
                Text("将永久删除「\(skill.title)」及其所有器材和时间记录，此操作不可撤销。")
            }
        }
        .onAppear {
            ensureBudgetExists()
            updateTimerState()
        }
        .onChange(of: shouldTick) { _, _ in
            updateTimerState()
        }
        .onDisappear { stopTimer() }
    }
    
    // MARK: - Budget Card (Redesigned)
    
    private func budgetCard(_ budget: BudgetSettings) -> some View {
        VStack(spacing: Design.Spacing.md) {
            // 顶行：状态灯 + 状态文字 + 余额
            HStack(spacing: Design.Spacing.sm) {
                TrafficLightView(status: budget.trafficLight, size: 8)
                
                Text(budget.statusMessage)
                    .font(Design.Fonts.label(size: 13))
                    .foregroundStyle(budgetStatusColor(for: budget.trafficLight))
                
                Spacer()
                
                Text("¥\(String(format: "%.0f", budget.remaining))")
                    .font(Design.Fonts.delta(size: 16))
                    .foregroundStyle(budget.isHealthy ? Design.Colors.positive : Design.Colors.accent)
                    .monospacedDigit()
            }
            
            // 渐变进度条
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Design.Colors.dotInactive.opacity(0.5))
                        .frame(height: 6)
                    
                    RoundedRectangle(cornerRadius: 4)
                        .fill(
                            LinearGradient(
                                colors: budgetGradientColors(for: budget.trafficLight),
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(
                            width: min(geo.size.width * budget.usageRatio, geo.size.width),
                            height: 6
                        )
                        .animation(.spring(response: 0.5, dampingFraction: 0.7), value: budget.usageRatio)
                }
            }
            .frame(height: 6)
            
            // 底部统计
            HStack {
                Text("已花费 ¥\(String(format: "%.0f", budget.currentMonthSpent))")
                    .font(Design.Fonts.label(size: 11))
                    .foregroundStyle(Design.Colors.textTertiary)
                Spacer()
                Text("额度 ¥\(String(format: "%.0f", budget.monthlyBudget))")
                    .font(Design.Fonts.label(size: 11))
                    .foregroundStyle(Design.Colors.textTertiary)
            }
        }
        .bentoCard()
    }
    
    private func budgetStatusColor(for light: TrafficLight) -> Color {
        switch light {
        case .green: return Design.Colors.positive
        case .yellow: return Color(red: 180/255, green: 155/255, blue: 60/255)
        case .red: return Design.Colors.accent
        }
    }
    
    private func budgetGradientColors(for light: TrafficLight) -> [Color] {
        switch light {
        case .green:
            return [Design.Colors.positive.opacity(0.7), Design.Colors.positive]
        case .yellow:
            return [Design.Colors.positive.opacity(0.6), Color(red: 220/255, green: 180/255, blue: 60/255)]
        case .red:
            return [Color(red: 220/255, green: 180/255, blue: 60/255), Design.Colors.accent]
        }
    }
    
    // MARK: - Prompts & Tooltips
    
    private var tipBanner: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "lightbulb.fill")
                .foregroundStyle(.yellow)
                .font(.system(size: 16))
            
            VStack(alignment: .leading, spacing: 4) {
                Text("快速提示")
                    .font(Design.Fonts.label(size: 14))
                    .foregroundStyle(Design.Colors.textPrimary)
                Text("点击卡片可查看技能详情与记录，长按卡片可以进行删除。")
                    .font(Design.Fonts.label(size: 12))
                    .foregroundStyle(Design.Colors.textSecondary)
                    .multilineTextAlignment(.leading)
            }
            Spacer()
            
            Button(action: {
                withAnimation {
                    hasSeenTip = true
                }
            }) {
                Image(systemName: "xmark")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(Design.Colors.textTertiary)
                    .padding(6)
                    .background(Color.black.opacity(0.05))
                    .clipShape(Circle())
            }
            .buttonStyle(.plain)
        }
        .padding(Design.Spacing.md)
        .background(Design.Colors.accent.opacity(0.08)) // 微妙的高亮背景
        .clipShape(RoundedRectangle(cornerRadius: Design.Radius.md))
        .overlay(
            RoundedRectangle(cornerRadius: Design.Radius.md)
                .stroke(Design.Colors.accent.opacity(0.2), lineWidth: 1)
        )
    }
    
    // MARK: - Empty State
    
    private var emptyState: some View {
        VStack(spacing: Design.Spacing.lg) {
            Image(systemName: "sparkles")
                .font(.system(size: 72))
                .foregroundStyle(
                    LinearGradient(colors: [Design.Colors.accent, .yellow], startPoint: .topLeading, endPoint: .bottomTrailing)
                )
                .scaleEffect(isSparkleFloating ? 1.05 : 0.95)
                .offset(y: isSparkleFloating ? -8 : 8)
                .animation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true), value: isSparkleFloating)
                .onAppear {
                    isSparkleFloating = true
                }
            
            VStack(spacing: Design.Spacing.sm) {
                Text("还没有记录任何技能")
                    .font(Design.Fonts.cardTitle(size: 20))
                    .foregroundStyle(Design.Colors.textPrimary)
                
                Text("点击右上角 + 添加你的第一个技能\n开始量化你的热爱")
                    .font(Design.Fonts.body())
                    .foregroundStyle(Design.Colors.textSecondary)
                    .multilineTextAlignment(.center)
            }
            
            Button(action: { showingAddSheet = true }) {
                HStack(spacing: 8) {
                    Image(systemName: "plus")
                    Text("添加技能")
                }
                .font(Design.Fonts.cardTitle(size: 15))
                .foregroundStyle(Design.Colors.card)
                .padding(.horizontal, Design.Spacing.lg)
                .padding(.vertical, Design.Spacing.md)
                .background(Design.Colors.accent)
                .clipShape(RoundedRectangle(cornerRadius: Design.Radius.md))
            }
            .appleButtonStyle()
        }
    }
    
    // MARK: - Timer
    
    private func startTimer() {
        guard timer == nil else { return }
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            currentTime = Date()
        }
        timer?.tolerance = 0.2
    }
    
    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }
    
    private func updateTimerState() {
        if shouldTick {
            startTimer()
        } else {
            stopTimer()
        }
    }
    
    private func ensureBudgetExists() {
        if budgetList.isEmpty {
            modelContext.insert(BudgetSettings())
        }
    }
}

// MARK: - Hobby Card (Redesigned)

struct SkillCard: View {
    let skill: Hobby
    let currentTime: Date
    
    @Environment(\.suppressBackgroundAnimations) private var suppressAnimations
    
    private var cph: Double {
        skill.realtimeCPH(at: currentTime)
    }
    
    /// Theme color derived from skill title
    private var themeColor: Color {
        Design.Colors.morandiColor(for: skill.title)
    }
    
    /// Very light tint for card background
    private var cardTint: Color {
        themeColor.opacity(0.15)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: Design.Spacing.sm + 2) {
            // 标题行：emoji + 名称 + 在线指示
            HStack(spacing: 6) {
                AnimatedEmojiView(
                    emoji: skill.displayEmoji,
                    size: 20,
                    // 停止背景动画：sheet 打开时停止所有卡片的 Lottie，节省 CPU/GPU
                    isAnimating: skill.isSessionActive && !skill.isPaused && !suppressAnimations
                )
                    .activeEmojiBreathe(skill.isSessionActive)
                Text(skill.title)
                    .font(Design.Fonts.cardTitle())
                    .foregroundStyle(Design.Colors.textPrimary)
                    .lineLimit(1)
                
                Spacer()
                
                if skill.isSessionActive {
                    Circle()
                        .fill(Design.Colors.positive)
                        .frame(width: 8, height: 8)
                        .shadow(color: Design.Colors.positive.opacity(0.6), radius: 4)
                }
            }
            
            // CPH 核心数值 — ¥10.7 /h (superscript)
            HStack(alignment: .top, spacing: 0) {
                Text("¥")
                    .font(Design.Fonts.label(size: 14))
                    .foregroundStyle(Design.Colors.textSecondary)
                    .padding(.top, 6)
                Text(cph.isInfinite ? "—" : String(format: "%.1f", cph))
                    .font(Design.Fonts.delta(size: 28))
                    .foregroundStyle(Design.Colors.textPrimary)
                    .monospacedDigit()
                    .contentTransition(.numericText(value: cph)) // 增加：数字滚动动画
                    .animation(.spring(response: 0.3, dampingFraction: 0.6), value: cph)
                Text("/h")
                    .font(.system(size: 9, weight: .semibold, design: .rounded))
                    .foregroundStyle(Design.Colors.textTertiary)
                    .baselineOffset(14)
                    .padding(.leading, 1)
            }
            
            // 激情指示
            WeightIndicator(valueIndex: skill.valueIndex, dotSize: 5)
            
            // 底部：等级 emoji + 图标化资产统计
            HStack(spacing: 6) {
                // 等级 SF Symbol 胶囊（固定徽章）
                Image(systemName: skill.achievementTier.systemIcon)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(Design.Colors.textTertiary)
                    .padding(.horizontal, 5)
                    .padding(.vertical, 3)
                    .background(themeColor.opacity(0.2))
                    .clipShape(Capsule())
                
                Spacer()
                
                // 图标化资产统计
                HStack(spacing: 10) {
                    HStack(spacing: 3) {
                        Image(systemName: "cube.fill")
                            .font(.system(size: 9))
                            .foregroundStyle(Design.Colors.textTertiary)
                        Text("\(skill.hardAssets.count)")
                            .font(Design.Fonts.label(size: 11))
                            .foregroundStyle(Design.Colors.textTertiary)
                    }
                    HStack(spacing: 3) {
                        Image(systemName: "clock.fill")
                            .font(.system(size: 9))
                            .foregroundStyle(Design.Colors.textTertiary)
                        Text("\(String(format: "%.1f", skill.totalHours))h")
                            .font(Design.Fonts.label(size: 11))
                            .foregroundStyle(Design.Colors.textTertiary)
                    }
                }
            }
        }
        .bentoCard(background: blendColor(cardTint, with: Design.Colors.card, by: 0.7))
    }
}

// MARK: - Color Blend Helper (iOS 17 compatible)

private func blendColor(_ color1: Color, with color2: Color, by fraction: CGFloat) -> Color {
    let uic1 = UIColor(color1)
    let uic2 = UIColor(color2)
    var r1: CGFloat = 0, g1: CGFloat = 0, b1: CGFloat = 0, a1: CGFloat = 0
    var r2: CGFloat = 0, g2: CGFloat = 0, b2: CGFloat = 0, a2: CGFloat = 0
    uic1.getRed(&r1, green: &g1, blue: &b1, alpha: &a1)
    uic2.getRed(&r2, green: &g2, blue: &b2, alpha: &a2)
    return Color(
        red: r1 + (r2 - r1) * fraction,
        green: g1 + (g2 - g1) * fraction,
        blue: b1 + (b2 - b1) * fraction,
        opacity: a1 + (a2 - a1) * fraction
    )
}

// MARK: - View Extensions

extension View {
    /// 兼容 iOS 17 的滚动视差效果
    @ViewBuilder
    func scrollTransitionIfAvailable() -> some View {
        if #available(iOS 17.0, *) {
            self.scrollTransition(.animated.threshold(.visible(0.1))) { content, phase in
                content
                    .opacity(phase.isIdentity ? 1.0 : 0.8)
                    .scaleEffect(phase.isIdentity ? 1.0 : 0.95)
            }
        } else {
            self
        }
    }
}
