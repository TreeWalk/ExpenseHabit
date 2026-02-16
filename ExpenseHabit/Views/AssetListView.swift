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
                    VStack(spacing: Design.Spacing.sm) {
                        // 预算红绿灯 Banner
                        if let budget = budget {
                            budgetBanner(budget)
                                .padding(.horizontal, Design.Spacing.md)
                                .padding(.top, Design.Spacing.sm)
                        }
                        
                        LazyVGrid(columns: columns, spacing: Design.Spacing.sm) {
                            ForEach(hobbies) { hobby in
                                NavigationLink(destination: HobbyDetailView(hobby: hobby)) {
                                    HobbyCard(hobby: hobby, currentTime: currentTime)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal, Design.Spacing.md)
                        .padding(.bottom, Design.Spacing.md)
                    }
                }
            }
        }
        .navigationTitle("昂贵的爱好")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button(action: { showingAddSheet = true }) {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 22))
                        .foregroundStyle(Design.Colors.accent)
                }
            }
        }
        .sheet(isPresented: $showingAddSheet) {
            AddHobbyView()
        }
        .onAppear {
            ensureBudgetExists()
            startTimer()
        }
        .onDisappear { stopTimer() }
    }
    
    // MARK: - Budget Banner
    
    private func budgetBanner(_ budget: BudgetSettings) -> some View {
        HStack(spacing: Design.Spacing.sm) {
            TrafficLightView(status: budget.trafficLight, size: 10)
            
            Text(budget.statusMessage)
                .font(Design.Fonts.label(size: 13))
                .foregroundStyle(bannerColor(for: budget.trafficLight))
            
            Spacer()
            
            Text("¥\(String(format: "%.0f", budget.remaining))")
                .font(Design.Fonts.delta(size: 14))
                .foregroundStyle(budget.isHealthy ? Design.Colors.positive : Design.Colors.accent)
                .monospacedDigit()
        }
        .padding(Design.Spacing.sm + 4)
        .background(bannerBg(for: budget.trafficLight))
        .clipShape(RoundedRectangle(cornerRadius: Design.Radius.sm))
    }
    
    private func bannerColor(for light: TrafficLight) -> Color {
        switch light {
        case .green: return Design.Colors.positive
        case .yellow: return Color(red: 180/255, green: 140/255, blue: 30/255)
        case .red: return Design.Colors.accent
        }
    }
    
    private func bannerBg(for light: TrafficLight) -> Color {
        switch light {
        case .green: return Design.Colors.positive.opacity(0.08)
        case .yellow: return Color(red: 230/255, green: 180/255, blue: 60/255).opacity(0.08)
        case .red: return Design.Colors.accent.opacity(0.08)
        }
    }
    
    // MARK: - Empty State
    
    private var emptyState: some View {
        VStack(spacing: Design.Spacing.lg) {
            Text("📦")
                .font(.system(size: 64))
            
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

// MARK: - Hobby Card

struct HobbyCard: View {
    let hobby: Hobby
    let currentTime: Date
    
    private var cph: Double {
        hobby.realtimeCPH(at: currentTime)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: Design.Spacing.sm) {
            // 标题 + 在线状态
            HStack {
                Text(hobby.displayEmoji)
                    .font(.system(size: 20))
                Text(hobby.title)
                    .font(Design.Fonts.cardTitle())
                    .foregroundStyle(Design.Colors.textPrimary)
                    .lineLimit(1)
                
                Spacer()
                
                if hobby.isSessionActive {
                    Circle()
                        .fill(Design.Colors.positive)
                        .frame(width: 8, height: 8)
                }
            }
            
            // CPH 数值
            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Text("¥")
                    .font(Design.Fonts.label(size: 14))
                    .foregroundStyle(Design.Colors.textSecondary)
                Text(cph.isInfinite ? "—" : String(format: "%.1f", cph))
                    .font(Design.Fonts.delta(size: 22))
                    .foregroundStyle(Design.Colors.textPrimary)
                    .monospacedDigit()
                Text("/h")
                    .font(Design.Fonts.label(size: 12))
                    .foregroundStyle(Design.Colors.textTertiary)
            }
            
            // 爽感指示
            WeightIndicator(valueIndex: hobby.valueIndex, dotSize: 5)
            
            // 资产统计 + 成就等级
            HStack(spacing: 6) {
                Text(hobby.achievementTier.icon)
                    .font(.system(size: 10))
                Text(hobby.achievementTier.rawValue)
                    .font(Design.Fonts.label(size: 11))
                    .foregroundStyle(Design.Colors.textSecondary)
                
                Spacer()
                
                // 硬/软资产数量
                HStack(spacing: 4) {
                    Image(systemName: "cube.fill")
                        .font(.system(size: 8))
                        .foregroundStyle(Design.Colors.textTertiary)
                    Text("\(hobby.hardAssets.count)")
                        .font(Design.Fonts.label(size: 10))
                        .foregroundStyle(Design.Colors.textTertiary)
                    Image(systemName: "clock.fill")
                        .font(.system(size: 8))
                        .foregroundStyle(Design.Colors.textTertiary)
                    Text("\(hobby.softAssets.count)")
                        .font(Design.Fonts.label(size: 10))
                        .foregroundStyle(Design.Colors.textTertiary)
                }
            }
        }
        .bentoCard()
    }
}
