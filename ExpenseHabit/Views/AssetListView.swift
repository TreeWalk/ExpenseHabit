import SwiftUI
import SwiftData

/// 爱好列表 — Bento Grid 布局 + 预算红绿灯
struct HobbyListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Hobby.createdAt, order: .reverse) private var hobbies: [Hobby]
    @Query private var budgetList: [BudgetSettings]
    
    @State private var showingAddSheet = false
    @State private var currentTime = Date()
    @State private var timer: Timer?
    @State private var hobbyToDelete: Hobby?
    
    private var budget: BudgetSettings? {
        budgetList.first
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
                        
                        LazyVGrid(columns: columns, spacing: Design.Spacing.sm) {
                            ForEach(hobbies) { hobby in
                                NavigationLink(destination: HobbyDetailView(hobby: hobby)) {
                                    HobbyCard(hobby: hobby, currentTime: currentTime)
                                }
                                .buttonStyle(.plain)
                                .contextMenu {
                                    Button(role: .destructive) {
                                        hobbyToDelete = hobby
                                    } label: {
                                        Label("删除爱好", systemImage: "trash")
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, Design.Spacing.md)
                        .padding(.bottom, Design.Spacing.md)
                    }
                }
            }
        }
        .navigationTitle("昂贵的爱好")
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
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
            AddHobbyView()
        }
        .alert("确认删除", isPresented: Binding(
            get: { hobbyToDelete != nil },
            set: { if !$0 { hobbyToDelete = nil } }
        )) {
            Button("删除", role: .destructive) {
                if let hobby = hobbyToDelete {
                    withAnimation {
                        modelContext.delete(hobby)
                        try? modelContext.save()
                    }
                }
                hobbyToDelete = nil
            }
            Button("取消", role: .cancel) {
                hobbyToDelete = nil
            }
        } message: {
            if let hobby = hobbyToDelete {
                Text("将永久删除「\(hobby.title)」及其所有器材和时间记录，此操作不可撤销。")
            }
        }
        .onAppear {
            ensureBudgetExists()
            startTimer()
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
                Text("已消费 ¥\(String(format: "%.0f", budget.currentMonthSpent))")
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
    
    // MARK: - Empty State
    
    private var emptyState: some View {
        VStack(spacing: Design.Spacing.lg) {
            AnimatedEmojiView(emoji: "✨", size: 72)
            
            VStack(spacing: Design.Spacing.sm) {
                Text("还没有记录任何爱好")
                    .font(Design.Fonts.cardTitle(size: 20))
                    .foregroundStyle(Design.Colors.textPrimary)
                
                Text("点击右上角 + 添加你的第一个昂贵爱好\n开始量化你的热爱")
                    .font(Design.Fonts.body())
                    .foregroundStyle(Design.Colors.textSecondary)
                    .multilineTextAlignment(.center)
            }
            
            Button(action: { showingAddSheet = true }) {
                HStack(spacing: 8) {
                    Image(systemName: "plus")
                    Text("添加爱好")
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
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            currentTime = Date()
        }
    }
    
    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }
    
    private func ensureBudgetExists() {
        if budgetList.isEmpty {
            modelContext.insert(BudgetSettings())
        }
    }
}

// MARK: - Hobby Card (Redesigned)

struct HobbyCard: View {
    let hobby: Hobby
    let currentTime: Date
    
    private var cph: Double {
        hobby.realtimeCPH(at: currentTime)
    }
    
    /// Theme color derived from hobby title
    private var themeColor: Color {
        Design.Colors.morandiColor(for: hobby.title)
    }
    
    /// Very light tint for card background
    private var cardTint: Color {
        themeColor.opacity(0.15)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: Design.Spacing.sm + 2) {
            // 标题行：emoji + 名称 + 在线指示
            HStack(spacing: 6) {
                AnimatedEmojiView(emoji: hobby.displayEmoji, size: 20, isAnimating: hobby.isSessionActive && !hobby.isPaused)
                    .activeEmojiBreathe(hobby.isSessionActive)
                Text(hobby.title)
                    .font(Design.Fonts.cardTitle())
                    .foregroundStyle(Design.Colors.textPrimary)
                    .lineLimit(1)
                
                Spacer()
                
                if hobby.isSessionActive {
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
                Text("/h")
                    .font(.system(size: 9, weight: .semibold, design: .rounded))
                    .foregroundStyle(Design.Colors.textTertiary)
                    .baselineOffset(14)
                    .padding(.leading, 1)
            }
            
            // 爽感指示
            WeightIndicator(valueIndex: hobby.valueIndex, dotSize: 5)
            
            // 底部：等级 emoji + 图标化资产统计
            HStack(spacing: 6) {
                // 等级 emoji 胶囊（不播动画，固定徽章）
                AnimatedEmojiView(emoji: hobby.achievementTier.icon, size: 14, isAnimating: false)
                    .padding(.horizontal, 5)
                    .padding(.vertical, 2)
                    .background(themeColor.opacity(0.2))
                    .clipShape(Capsule())
                
                Spacer()
                
                // 图标化资产统计
                HStack(spacing: 10) {
                    HStack(spacing: 3) {
                        Image(systemName: "cube.fill")
                            .font(.system(size: 9))
                            .foregroundStyle(Design.Colors.textTertiary)
                        Text("\(hobby.hardAssets.count)")
                            .font(Design.Fonts.label(size: 11))
                            .foregroundStyle(Design.Colors.textTertiary)
                    }
                    HStack(spacing: 3) {
                        Image(systemName: "clock.fill")
                            .font(.system(size: 9))
                            .foregroundStyle(Design.Colors.textTertiary)
                        Text("\(String(format: "%.1f", hobby.totalHours))h")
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
