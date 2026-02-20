import SwiftUI
import SwiftData

/// 爱好详情页 — CPH 实时跟踪 + 资产列表
struct HobbyDetailView: View {
    @Bindable var hobby: Hobby
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var currentTime = Date()
    @State private var timer: Timer?
    @State private var showAddHardAsset = false
    @State private var showAddSoftAsset = false
    @State private var showUpdateEnjoyment = false
    @State private var showEndSessionRating = false
    @State private var showParticles = false
    
    private var realtimeCPH: Double {
        hobby.realtimeCPH(at: currentTime)
    }
    
    private var elapsedString: String {
        if hobby.isSessionActive {
            let total = hobby.totalSeconds + hobby.sessionElapsed(at: currentTime)
            return formatDuration(total)
        }
        return formatDuration(hobby.totalSeconds)
    }
    
    var body: some View {
        ZStack {
            Design.Colors.background
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 0) {
                    // 活动脉冲
                    ActivityPulse(isActive: hobby.isSessionActive)
                    
                    Spacer().frame(height: Design.Spacing.xl)
                    
                    // 主 Emoji (伴随呼吸脉冲)
                    Text(hobby.displayEmoji)
                        .font(.system(size: 64))
                        .activeEmojiBreathe(hobby.isSessionActive)
                        .padding(.bottom, Design.Spacing.md)
                    
                    // CPH 标签
                    Text("COST PER HOUR")
                        .font(Design.Fonts.label(size: 11))
                        .foregroundStyle(Design.Colors.textTertiary)
                        .tracking(3)
                    
                    Spacer().frame(height: Design.Spacing.sm)
                    
                    // Zen Number — CPH 核心显示
                    RollingNumberView(
                        value: realtimeCPH,
                        font: Design.Fonts.zenNumber(size: 52),
                        color: Design.Colors.textPrimary
                    )
                    
                    Spacer().frame(height: Design.Spacing.md)
                    
                    // 爽感点位 (可点击调整)
                    Button(action: { 
                        HapticManager.buttonTapped()
                        showUpdateEnjoyment = true 
                    }) {
                        VStack(spacing: Design.Spacing.xs) {
                            WeightIndicator(valueIndex: hobby.valueIndex)
                            
                            HStack(spacing: 4) {
                                Text("爽感 \(hobby.valueIndex)/10")
                                    .font(Design.Fonts.label(size: 11))
                                    .foregroundStyle(Design.Colors.textTertiary)
                                Image(systemName: "pencil")
                                    .font(.system(size: 10))
                                    .foregroundStyle(Design.Colors.textTertiary.opacity(0.5))
                            }
                        }
                        .padding(.vertical, Design.Spacing.xs)
                        .padding(.horizontal, Design.Spacing.md)
                        .background(Design.Colors.card.opacity(0.01)) // Increase hit area
                    }
                    .buttonStyle(.plain)
                    
                    Spacer().frame(height: Design.Spacing.lg)
                    
                    // 累计时长
                    HStack(spacing: 6) {
                        Image(systemName: "clock")
                            .font(.system(size: 12))
                            .foregroundStyle(Design.Colors.textTertiary)
                        Text(elapsedString)
                            .font(Design.Fonts.delta(size: 16))
                            .foregroundStyle(Design.Colors.textSecondary)
                            .monospacedDigit()
                    }
                    
                    Spacer().frame(height: Design.Spacing.xl)
                    
                    // Bento Delta
                    BentoDeltaRow(
                        sessionDrop: 0,
                        tier: hobby.achievementTier,
                        totalHours: hobby.totalHours
                    )
                    .padding(.horizontal, Design.Spacing.md)
                    
                    Spacer().frame(height: Design.Spacing.lg)
                    
                    // 计时按钮
                    ZStack {
                        Button(action: toggleSession) {
                            Text(hobby.isSessionActive ? "完成练习 (Finish)" : "开始热爱 (Start Session)")
                                .font(Design.Fonts.cardTitle(size: 16))
                                .foregroundStyle(Design.Colors.card)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, Design.Spacing.md)
                                .background(
                                    hobby.isSessionActive
                                        ? Design.Colors.positive
                                        : Design.Colors.accent
                                )
                                .clipShape(RoundedRectangle(cornerRadius: Design.Radius.md))
                        }
                        .appleButtonStyle()
                        
                        ParticleBurstView(emoji: hobby.displayEmoji, isTriggered: $showParticles)
                            .allowsHitTesting(false)
                    }
                    .padding(.horizontal, Design.Spacing.md)
                    
                    Spacer().frame(height: Design.Spacing.xl)
                    
                    // ===== 资产板块 =====
                    assetSection
                }
            }
        }
        .navigationTitle(hobby.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button("添加器材 (硬资产)", systemImage: "cube.fill") {
                        showAddHardAsset = true
                    }
                    Button("补录时长 (软资产)", systemImage: "clock.badge.plus") {
                        showAddSoftAsset = true
                    }
                } label: {
                    Image(systemName: "plus.circle")
                        .foregroundStyle(Design.Colors.accent)
                }
            }
        }
        .sheet(isPresented: $showAddHardAsset) {
            AddHardAssetView(hobby: hobby)
        }
        .sheet(isPresented: $showAddSoftAsset) {
            AddSoftAssetView(hobby: hobby)
        }
        .sheet(isPresented: $showUpdateEnjoyment) {
            UpdateEnjoymentSheet(hobby: hobby)
        }
        .sheet(isPresented: $showEndSessionRating) {
            UpdateEnjoymentSheet(hobby: hobby)
                .onDisappear {
                    // When the sheet closes, actually end the session if it's still active
                    if hobby.isSessionActive {
                        hobby.endSession()
                        HapticManager.sessionEnd(crossedThreshold: false)
                        stopTimer()
                    }
                }
        }
        .onAppear {
            if hobby.isSessionActive { startTimer() }
        }
        .onDisappear { stopTimer() }
    }
    
    // MARK: - Asset Section
    
    private var assetSection: some View {
        VStack(alignment: .leading, spacing: Design.Spacing.md) {
            // 硬资产
            VStack(alignment: .leading, spacing: Design.Spacing.sm) {
                HStack {
                    Image(systemName: "cube.fill")
                        .font(.system(size: 12))
                        .foregroundStyle(Design.Colors.accent)
                    Text("硬资产 · 器材")
                        .font(Design.Fonts.label())
                        .foregroundStyle(Design.Colors.textSecondary)
                    Spacer()
                    Text("总投入 ¥\(String(format: "%.0f", hobby.totalCost))")
                        .font(Design.Fonts.label(size: 12))
                        .foregroundStyle(Design.Colors.textTertiary)
                        .monospacedDigit()
                }
                
                if hobby.hardAssets.isEmpty {
                    emptyAssetHint(text: "还没有器材，点击右上角 + 添加", icon: "cube")
                } else {
                    ForEach(hobby.hardAssets.sorted(by: { $0.purchaseDate > $1.purchaseDate })) { asset in
                        HStack {
                            Text(asset.name)
                                .font(Design.Fonts.body(size: 14))
                                .foregroundStyle(Design.Colors.textPrimary)
                            Spacer()
                            Text("¥\(String(format: "%.0f", asset.cost))")
                                .font(Design.Fonts.delta(size: 14))
                                .foregroundStyle(Design.Colors.textPrimary)
                                .monospacedDigit()
                        }
                        .padding(.vertical, Design.Spacing.xs)
                    }
                }
            }
            .bentoCard()
            
            // 软资产
            VStack(alignment: .leading, spacing: Design.Spacing.sm) {
                HStack {
                    Image(systemName: "clock.fill")
                        .font(.system(size: 12))
                        .foregroundStyle(Design.Colors.positive)
                    Text("软资产 · 时间经历")
                        .font(Design.Fonts.label())
                        .foregroundStyle(Design.Colors.textSecondary)
                    Spacer()
                    Text("总时长 \(String(format: "%.1f", hobby.totalHours))h")
                        .font(Design.Fonts.label(size: 12))
                        .foregroundStyle(Design.Colors.textTertiary)
                        .monospacedDigit()
                }
                
                if hobby.softAssets.isEmpty {
                    emptyAssetHint(text: "开始计时或手动补录时间", icon: "clock")
                } else {
                    ForEach(hobby.softAssets.sorted(by: { $0.date > $1.date }).prefix(10)) { asset in
                        HStack {
                            Text(asset.title)
                                .font(Design.Fonts.body(size: 14))
                                .foregroundStyle(Design.Colors.textPrimary)
                            Spacer()
                            Text(asset.durationFormatted)
                                .font(Design.Fonts.delta(size: 14))
                                .foregroundStyle(Design.Colors.positive)
                                .monospacedDigit()
                        }
                        .padding(.vertical, Design.Spacing.xs)
                    }
                }
            }
            .bentoCard()
        }
        .padding(.horizontal, Design.Spacing.md)
        .padding(.bottom, Design.Spacing.xl)
    }
    
    private func emptyAssetHint(text: String, icon: String) -> some View {
        HStack(spacing: Design.Spacing.sm) {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundStyle(Design.Colors.textTertiary)
            Text(text)
                .font(Design.Fonts.label(size: 12))
                .foregroundStyle(Design.Colors.textTertiary)
        }
        .padding(.vertical, Design.Spacing.sm)
    }
    
    // MARK: - Actions
    
    private func toggleSession() {
        HapticManager.buttonTapped()
        if hobby.isSessionActive {
            // Ask for rating before ending
            showEndSessionRating = true
        } else {
            hobby.startSession()
            HapticManager.sessionStart()
            showParticles = true
            startTimer()
        }
    }
    
    private func startTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
            currentTime = Date()
        }
    }
    
    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }
    
    private func formatDuration(_ seconds: Double) -> String {
        let totalSeconds = Int(seconds)
        let h = totalSeconds / 3600
        let m = (totalSeconds % 3600) / 60
        let s = totalSeconds % 60
        if h > 0 {
            return String(format: "%d:%02d:%02d", h, m, s)
        }
        return String(format: "%02d:%02d", m, s)
    }
}
