import SwiftUI
import SwiftData
import ActivityKit

/// 技能详情页 — CPH 实时跟踪 + 资产列表
struct SkillDetailView: View {
    @Bindable var skill: Hobby
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var currentTime = Date()
    @State private var timer: Timer?
    @State private var showAddHardAsset = false
    @State private var showAddSoftAsset = false
    @State private var showUpdateEnjoyment = false
    @State private var showEndSessionRating = false
    @State private var showParticles = false
    @State private var showEditInfo = false  // 编辑名称 + emoji
    @State private var showImmersiveSession = false
    /// CPH drop captured at the moment the session ends (shown after session completes)
    @State private var lastSessionDrop: Double? = nil
    
    // 页面入场连贯动画控制状态
    @State private var appearStagger = false
    
    private var isOverlayPresented: Bool {
        showEditInfo || showAddHardAsset || showAddSoftAsset || showUpdateEnjoyment || showEndSessionRating
    }
    
    private var shouldTick: Bool {
        skill.isSessionActive && !skill.isPaused && !isOverlayPresented
    }
    
    private var realtimeCPH: Double {
        skill.realtimeCPH(at: currentTime)
    }
    
    private var themeColor: Color {
        Design.Colors.morandiColor(for: skill.title)
    }
    
    private var elapsedString: String {
        if skill.isSessionActive {
            let total = skill.totalSeconds + skill.sessionElapsed(at: currentTime)
            return formatDuration(total)
        }
        return formatDuration(skill.totalSeconds)
    }
    
    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            Design.Colors.background
                .ignoresSafeArea()
            
            // Premium background watermark
            Image("LogoMono")
                .resizable()
                .scaledToFit()
                .frame(width: 400, height: 400)
                .foregroundStyle(Design.Colors.textTertiary)
                .opacity(0.03)
                .offset(x: 100, y: 100)
            
            ScrollView {
                VStack(spacing: 0) {
                    // 活动脉冲
                    ActivityPulse(isActive: skill.isSessionActive)
                    
                    Spacer().frame(height: Design.Spacing.xl)
                    
                    // 重新设计的主流体图标容器 (高级 3D 与 光晕悬浮)
                    FluidIconContainer(
                        emoji: skill.displayEmoji,
                        isActive: skill.isSessionActive,
                        isPaused: skill.isPaused,
                        themeColor: themeColor,
                        size: 110, // 放大图标，增强英雄视觉感
                        onTap: { showEditInfo = true }
                    )
                    .padding(.bottom, Design.Spacing.md)
                    // (可选) 搭配 iOS 18 Zoom 过渡更连贯：.navigationTransitionIfAvailableIf18(id: skill.id)
                    
                    // CPH 标签
                    Text("COST PER HOUR")
                        .font(Design.Fonts.label(size: 11))
                        .foregroundStyle(Design.Colors.accent)
                        .tracking(3)
                        .opacity(appearStagger ? 1 : 0)
                        .offset(y: appearStagger ? 0 : 25)
                    
                    Spacer().frame(height: Design.Spacing.sm)
                    
                    // Zen Number — CPH 核心显示
                    RollingNumberView(
                        value: realtimeCPH,
                        font: Design.Fonts.zenNumber(size: 52),
                        color: Design.Colors.textPrimary
                    )
                    .opacity(appearStagger ? 1 : 0)
                    .offset(y: appearStagger ? 0 : 25)
                    
                    Group {
                        if skill.totalHours < Hobby.cphDataCollectionHours {
                            Text("冷启动平滑中 · 时长不足 \(Int(Hobby.cphDataCollectionHours))h 按 \(Int(Hobby.cphDataCollectionHours))h 计")
                        } else {
                            Text("已进入真实 CPH 计算阶段")
                        }
                    }
                    .font(Design.Fonts.label(size: 11))
                    .foregroundStyle(Design.Colors.textSecondary)
                    .padding(.top, 2)
                    
                    Spacer().frame(height: Design.Spacing.md)
                    
                    // 激情点位 (可点击调整)
                    Button(action: { 
                        HapticManager.buttonTapped()
                        showUpdateEnjoyment = true 
                    }) {
                        VStack(spacing: Design.Spacing.xs) {
                            WeightIndicator(valueIndex: skill.valueIndex)
                            
                            HStack(spacing: 4) {
                                Text("激情 \(skill.valueIndex)/10")
                                    .font(Design.Fonts.label(size: 11))
                                    .foregroundStyle(Design.Colors.textSecondary)
                                Image(systemName: "pencil")
                                    .font(.system(size: 10))
                                    .foregroundStyle(Design.Colors.textSecondary.opacity(0.7))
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
                            .foregroundStyle(Design.Colors.textSecondary)
                        Text(elapsedString)
                            .font(Design.Fonts.delta(size: 16))
                            .foregroundStyle(Design.Colors.textPrimary)
                            .monospacedDigit()
                    }
                    .opacity(appearStagger ? 1 : 0)
                    .offset(y: appearStagger ? 0 : 25)
                    
                    HStack(spacing: 6) {
                        Image(systemName: "calendar.badge.clock")
                            .font(.system(size: 12))
                            .foregroundStyle(Design.Colors.textSecondary)
                        Text(skill.persistedDaysText(at: currentTime))
                            .font(Design.Fonts.label(size: 12))
                            .foregroundStyle(Design.Colors.textSecondary)
                            .monospacedDigit()
                    }
                    .padding(.top, 4)
                    .opacity(appearStagger ? 1 : 0)
                    .offset(y: appearStagger ? 0 : 25)
                    
                    // 重新进入沉浸式模式按钮（仅在计时中显示）
                    if skill.isSessionActive {
                        Spacer().frame(height: Design.Spacing.sm)
                        Button {
                            HapticManager.buttonTapped()
                            showImmersiveSession = true
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: "arrow.up.left.and.arrow.down.right")
                                    .font(.system(size: 11, weight: .medium))
                                Text(AppLocale.text(zhHans: "进入沉浸模式", en: "Enter immersive mode"))
                                    .font(Design.Fonts.label(size: 12))
                            }
                            .foregroundStyle(Design.Colors.accent)
                            .padding(.horizontal, Design.Spacing.md)
                            .padding(.vertical, Design.Spacing.xs + 2)
                            .background(
                                Capsule()
                                    .fill(Design.Colors.accent.opacity(0.1))
                            )
                        }
                        .buttonStyle(.plain)
                    }
                    
                    Spacer().frame(height: Design.Spacing.xl)
                    
                    // Bento Delta — tier card only; session drop shown in end-session sheet
                    BentoDeltaRow(
                        tier: skill.achievementTier,
                        totalHours: skill.totalHours
                    )
                    .padding(.horizontal, Design.Spacing.md)
                    
                    Spacer().frame(height: Design.Spacing.lg)
                    
                    // 暂停/恢复按钮（仅在计时中显示）
                    if skill.isSessionActive {
                        Button(action: togglePause) {
                            HStack(spacing: 8) {
                                Image(systemName: skill.isPaused ? "play.fill" : "pause.fill")
                                    .font(.system(size: 14, weight: .bold))
                                Text(skill.isPaused ? AppLocale.text(zhHans: "继续", en: "Resume") : AppLocale.text(zhHans: "暂停", en: "Pause"))
                                    .font(Design.Fonts.cardTitle(size: 14))
                            }
                            .foregroundStyle(skill.isPaused ? Design.Colors.accent : Design.Colors.textPrimary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, Design.Spacing.sm)
                            .background(
                                RoundedRectangle(cornerRadius: Design.Radius.md)
                                    .stroke(skill.isPaused ? Design.Colors.accent : Design.Colors.cardBorder, lineWidth: 1.5)
                            )
                        }
                        .appleButtonStyle()
                        .padding(.horizontal, Design.Spacing.md)
                        
                        Spacer().frame(height: Design.Spacing.sm)
                    }
                    
                    // 计时按钮
                    ZStack {
                        Button(action: toggleSession) {
                            Text(skill.isSessionActive ? AppLocale.text(zhHans: "完成练习", en: "Finish session") : AppLocale.text(zhHans: "开始热爱", en: "Start session"))
                                .font(Design.Fonts.cardTitle(size: 16))
                                .foregroundStyle(Design.Colors.card)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, Design.Spacing.md)
                                .background(
                                    skill.isSessionActive
                                        ? Design.Colors.positive
                                        : Design.Colors.accent
                                )
                                .clipShape(RoundedRectangle(cornerRadius: Design.Radius.md))
                        }
                        .appleButtonStyle()
                        
                        ParticleBurstView(emoji: skill.displayEmoji, isTriggered: $showParticles)
                            .allowsHitTesting(false)
                    }
                    .padding(.horizontal, Design.Spacing.md)
                    
                    Spacer().frame(height: Design.Spacing.xl)
                    
                    // ===== 资产板块 =====
                    assetSection
                        .opacity(appearStagger ? 1 : 0)
                        .offset(y: appearStagger ? 0 : 35)
                }
            }
        }
        .toolbar {
            // 左侧：简单编辑按鈕
            ToolbarItem(placement: .topBarLeading) {
                Button {
                    HapticManager.buttonTapped()
                    showEditInfo = true
                } label: {
                    Image(systemName: "pencil")
                        .foregroundStyle(Design.Colors.textPrimary)
                }
            }
            // 右侧：添加资产菜单
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button("添加器材 (硬资产)", systemImage: "cube.fill") {
                        showAddHardAsset = true
                    }
                    Button("补录时长 (软资产)", systemImage: "plus.circle") {
                        showAddSoftAsset = true
                    }
                } label: {
                    Image(systemName: "plus.circle")
                        .foregroundStyle(Design.Colors.accent)
                }
            }
        }
        .sheet(isPresented: $showEditInfo) {
            SkillEditSheet(skill: skill)
        }
        .sheet(isPresented: $showAddHardAsset) {
            AddHardAssetView(skill: skill)
        }
        .sheet(isPresented: $showAddSoftAsset) {
            AddSoftAssetView(skill: skill)
        }
        .sheet(isPresented: $showUpdateEnjoyment) {
            UpdateEnjoymentSheet(skill: skill)
        }
        .sheet(isPresented: $showEndSessionRating, onDismiss: {
            // If user cancelled (session still active), resume timing
            if skill.isSessionActive {
                if skill.isPaused {
                    skill.resumeSession()
                }
                updateTimerState()
                LiveActivityManager.shared.startActivity(skill: skill)
            }
        }) {
            UpdateEnjoymentSheet(skill: skill, sessionDrop: lastSessionDrop) {
                // onEndSession: finalize the session
                skill.endSession()
                HapticManager.sessionEnd(crossedThreshold: false)
                LiveActivityManager.shared.endActivity(skill: skill)
                stopTimer()
            }
        }
        .fullScreenCover(isPresented: $showImmersiveSession) {
            ImmersiveSessionView(skill: skill)
        }
        .onAppear {
            updateTimerState()
            withAnimation(.spring(response: 0.6, dampingFraction: 0.75, blendDuration: 0).delay(0.05)) {
                appearStagger = true
            }
        }
        .onChange(of: shouldTick) { _, _ in
            updateTimerState()
        }
        .onDisappear { stopTimer() }
    }
    
    // MARK: - Asset Section
    
    private var assetSection: some View {
        VStack(alignment: .leading, spacing: Design.Spacing.md) {
            // 硬资产
            VStack(alignment: .leading, spacing: Design.Spacing.sm) {
                NavigationLink(destination: HardAssetListView(skill: skill)) {
                    HStack {
                        Image(systemName: "cube.fill")
                            .font(.system(size: 12))
                            .foregroundStyle(Design.Colors.accent)
                        Text("硬资产 · 器材")
                            .font(Design.Fonts.label())
                            .foregroundStyle(Design.Colors.textPrimary)
                        Image(systemName: "chevron.right")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundStyle(Design.Colors.textSecondary)
                        Spacer()
                        Text("总花费 ¥\(String(format: "%.0f", skill.totalCost))")
                            .font(Design.Fonts.label(size: 12))
                            .foregroundStyle(Design.Colors.accent)
                            .monospacedDigit()
                    }
                }
                .buttonStyle(.plain)
                
                if skill.hardAssets.isEmpty {
                    emptyAssetHint(text: AppLocale.text(zhHans: "还没有器材，点击右上角 + 添加", en: "No gear yet. Tap + in the top-right to add one."), icon: "cube")
                } else {
                    ForEach(skill.hardAssets.sorted(by: { $0.purchaseDate > $1.purchaseDate }).prefix(5)) { asset in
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
                NavigationLink(destination: SoftAssetListView(skill: skill)) {
                    HStack {
                        Image(systemName: "clock.fill")
                            .font(.system(size: 12))
                            .foregroundStyle(Design.Colors.positive)
                        Text("软资产 · 时间经历")
                            .font(Design.Fonts.label())
                            .foregroundStyle(Design.Colors.textPrimary)
                        Image(systemName: "chevron.right")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundStyle(Design.Colors.textSecondary)
                        Spacer()
                        Text("总时长 \(String(format: "%.1f", skill.totalHours))h")
                            .font(Design.Fonts.label(size: 12))
                            .foregroundStyle(Design.Colors.positive)
                            .monospacedDigit()
                    }
                }
                .buttonStyle(.plain)
                
                if skill.softAssets.isEmpty {
                    emptyAssetHint(text: AppLocale.text(zhHans: "开始计时或手动补录时间", en: "Start a session or add time manually."), icon: "clock")
                } else {
                    ForEach(skill.softAssets.sorted(by: { $0.date > $1.date }).prefix(10)) { asset in
                        HStack(spacing: Design.Spacing.sm) {
                            // 来源图标
                            Image(systemName: asset.sourceIcon)
                                .font(.system(size: 11, weight: .medium))
                                .foregroundStyle(asset.isManual ? Design.Colors.accent : Design.Colors.positive)
                            Text(asset.title.isEmpty ? AppLocale.text(zhHans: "计时练习", en: "Timed session") : asset.title)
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
                .foregroundStyle(Design.Colors.textSecondary)
            Text(text)
                .font(Design.Fonts.label(size: 12))
                .foregroundStyle(Design.Colors.textSecondary)
        }
        .padding(.vertical, Design.Spacing.sm)
    }
    
    // MARK: - Actions
    
    private func toggleSession() {
        HapticManager.buttonTapped()
        if skill.isSessionActive {
            // Capture drop BEFORE ending — realtimeCPH still valid here
            let rawDrop = skill.cph - realtimeCPH
            lastSessionDrop = (rawDrop.isFinite && rawDrop > 0) ? rawDrop : nil
            // Pause session and show rating sheet (session finalized on confirm)
            skill.pauseSession()
            LiveActivityManager.shared.endActivity(skill: skill)
            stopTimer()
            showEndSessionRating = true
        } else {
            lastSessionDrop = nil   // Reset for new session
            skill.startSession()
            HapticManager.sessionStart()
            showParticles = true
            updateTimerState()
            // Start Live Activity
            LiveActivityManager.shared.startActivity(skill: skill)
            // Enter immersive mode
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                showImmersiveSession = true
            }
        }
    }
    
    private func togglePause() {
        HapticManager.buttonTapped()
        if skill.isPaused {
            skill.resumeSession()
        } else {
            skill.pauseSession()
        }
        updateTimerState()
        // Update Live Activity state
        LiveActivityManager.shared.updateActivity(skill: skill)
    }
    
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
    
    private func formatDuration(_ seconds: Double) -> String {
        let safeSeconds = seconds.isFinite ? max(0, seconds) : 0
        let totalSeconds = Int(safeSeconds.rounded(.down))
        let h = totalSeconds / 3600
        let m = (totalSeconds % 3600) / 60
        let s = totalSeconds % 60
        if h > 0 {
            return String(format: "%d:%02d:%02d", h, m, s)
        }
        return String(format: "%02d:%02d", m, s)
    }
}
import SwiftUI
import SwiftData

/// 沉浸式硬资产(器材)清单管理页
struct HardAssetListView: View {
    @Bindable var skill: Hobby
    @Environment(\.modelContext) private var modelContext
    
    // Sort descriptor inside standard View is somewhat hard to inject into @Query when filtering by a relation.
    // Instead we can just sort the relationship array locally as it's not massive.
    private var sortedAssets: [HardAsset] {
        skill.hardAssets.sorted { $0.purchaseDate > $1.purchaseDate }
    }
    
    var body: some View {
        ZStack {
            Design.Colors.background
                .ignoresSafeArea()
            
            if skill.hardAssets.isEmpty {
                emptyState
            } else {
                List {
                    // Header Section inline
                    Section {
                        HStack {
                            Text("总金额")
                                .font(Design.Fonts.body())
                                .foregroundStyle(Design.Colors.textSecondary)
                            Spacer()
                            Text("¥\(String(format: "%.2f", skill.totalCost))")
                                .font(Design.Fonts.delta(size: 20))
                                .foregroundStyle(Design.Colors.textPrimary)
                                .monospacedDigit()
                        }
                        .padding(.vertical, Design.Spacing.sm)
                        .listRowBackground(Design.Colors.card)
                    }
                    
                    Section {
                        ForEach(sortedAssets) { asset in
                            VStack(alignment: .leading, spacing: Design.Spacing.xs) {
                                HStack {
                                    Text(asset.name)
                                        .font(Design.Fonts.cardTitle(size: 16))
                                        .foregroundStyle(Design.Colors.textPrimary)
                                    Spacer()
                                    Text("¥\(String(format: "%.2f", asset.cost))")
                                        .font(Design.Fonts.delta(size: 16))
                                        .foregroundStyle(Design.Colors.textPrimary)
                                        .monospacedDigit()
                                }
                                
                                Text(asset.purchaseDate.formatted(date: .abbreviated, time: .omitted))
                                    .font(Design.Fonts.label(size: 13))
                                    .foregroundStyle(Design.Colors.textTertiary)
                            }
                            .padding(.vertical, Design.Spacing.xs)
                            .listRowBackground(Design.Colors.card)
                        }
                        .onDelete(perform: deleteAssets)
                    } header: {
                        Text("器材列表")
                    }
                }
                .scrollContentBackground(.hidden)
            }
        }
    }
    
    private var emptyState: some View {
        VStack(spacing: Design.Spacing.md) {
            Image(systemName: "cube.box")
                .font(.system(size: 48))
                .foregroundStyle(Design.Colors.textTertiary)
            Text("暂无器材")
                .font(Design.Fonts.cardTitle(size: 16))
                .foregroundStyle(Design.Colors.textSecondary)
            Text("你还没有为该项热爱购买任何设备")
                .font(Design.Fonts.label(size: 13))
                .foregroundStyle(Design.Colors.textTertiary)
        }
    }
    
    private func deleteAssets(offsets: IndexSet) {
        let snapshot = sortedAssets
        let targets = offsets.compactMap { index in
            snapshot.indices.contains(index) ? snapshot[index] : nil
        }
        guard !targets.isEmpty else { return }
        
        let targetIDs = Set(targets.map(\.id))
        withAnimation(.spring(response: 0.28, dampingFraction: 0.82)) {
            skill.hardAssets.removeAll { targetIDs.contains($0.id) }
        }
        for asset in targets {
            modelContext.delete(asset)
        }
        Task { @MainActor in
            try? modelContext.save()
        }
    }
}
import SwiftUI
import SwiftData

/// 沉浸式软资产(时间经过)清单管理页
struct SoftAssetListView: View {
    @Bindable var skill: Hobby
    @Environment(\.modelContext) private var modelContext
    
    private var sortedAssets: [SoftAsset] {
        skill.softAssets.sorted { $0.date > $1.date }
    }
    
    var body: some View {
        ZStack {
            Design.Colors.background
                .ignoresSafeArea()
            
            if skill.softAssets.isEmpty {
                emptyState
            } else {
                List {
                    // Header Section
                    Section {
                        HStack {
                            Text("总时长")
                                .font(Design.Fonts.body())
                                .foregroundStyle(Design.Colors.textSecondary)
                            Spacer()
                            Text("\(String(format: "%.1f", skill.totalHours)) h")
                                .font(Design.Fonts.delta(size: 20))
                                .foregroundStyle(Design.Colors.positive)
                                .monospacedDigit()
                        }
                        .padding(.vertical, Design.Spacing.sm)
                        .listRowBackground(Design.Colors.card)
                    }
                    
                    Section {
                        ForEach(sortedAssets) { asset in
                            VStack(alignment: .leading, spacing: Design.Spacing.xs) {
                                HStack {
                                    Text(asset.title.isEmpty ? AppLocale.text(zhHans: "计时练习", en: "Timed session") : asset.title)
                                        .font(Design.Fonts.cardTitle(size: 16))
                                        .foregroundStyle(Design.Colors.textPrimary)
                                    Spacer()
                                    Text(asset.durationFormatted)
                                        .font(Design.Fonts.delta(size: 16))
                                        .foregroundStyle(Design.Colors.positive)
                                        .monospacedDigit()
                                }
                                
                                HStack(spacing: 5) {
                                    // 来源标识徽章
                                    HStack(spacing: 3) {
                                        Image(systemName: asset.sourceIcon)
                                            .font(.system(size: 9, weight: .semibold))
                                        Text(asset.sourceLabel)
                                            .font(Design.Fonts.label(size: 10))
                                    }
                                    .foregroundStyle(asset.isManual ? Design.Colors.accent : Design.Colors.positive)
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 2)
                                    .background(
                                        Capsule()
                                            .fill(asset.isManual
                                                  ? Design.Colors.accent.opacity(0.1)
                                                  : Design.Colors.positive.opacity(0.1))
                                    )
                                    
                                    Text("·")
                                        .foregroundStyle(Design.Colors.textTertiary)
                                        .font(Design.Fonts.label(size: 11))
                                    
                                    Text(asset.date.formatted(date: .abbreviated, time: .shortened))
                                        .font(Design.Fonts.label(size: 11))
                                        .foregroundStyle(Design.Colors.textTertiary)
                                }
                            }
                            .padding(.vertical, Design.Spacing.xs)
                            .listRowBackground(Design.Colors.card)
                        }
                        .onDelete(perform: deleteAssets)
                    } header: {
                        Text("时间记录")
                    }
                }
                .scrollContentBackground(.hidden)
            }
        }
    }
    
    private var emptyState: some View {
        VStack(spacing: Design.Spacing.md) {
            Image("LogoMono")
                .resizable()
                .renderingMode(.template)
                .scaledToFit()
                .frame(width: 80, height: 80)
                .padding(24)
                .background(Circle().fill(Design.Colors.cardBorder.opacity(0.3)))
                .foregroundStyle(Design.Colors.textTertiary.opacity(0.4))
            Text("暂无记录")
                .font(Design.Fonts.cardTitle(size: 16))
                .foregroundStyle(Design.Colors.textSecondary)
            Text("该技能还没有开始计时或上传过耗时")
                .font(Design.Fonts.label(size: 13))
                .foregroundStyle(Design.Colors.textTertiary)
        }
    }
    
    private func deleteAssets(offsets: IndexSet) {
        let snapshot = sortedAssets
        let targets = offsets.compactMap { index in
            snapshot.indices.contains(index) ? snapshot[index] : nil
        }
        guard !targets.isEmpty else { return }
        
        let targetIDs = Set(targets.map(\.id))
        withAnimation(.spring(response: 0.28, dampingFraction: 0.82)) {
            skill.softAssets.removeAll { targetIDs.contains($0.id) }
        }
        for asset in targets {
            modelContext.delete(asset)
        }
        Task { @MainActor in
            try? modelContext.save()
        }
    }
}

// MARK: - Hobby Edit Sheet

/// 编辑技能的名称和 Emoji 图标
struct SkillEditSheet: View {
    @Bindable var skill: Hobby
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @State private var draftTitle: String = ""
    @State private var draftEmoji: String = ""
    @State private var showEmojiPicker = false

    private var previewEmoji: String {
        draftEmoji.isEmpty ? Hobby.defaultEmoji : draftEmoji
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Design.Colors.background.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: Design.Spacing.xl) {

                        // ── 图标预览 + 更换按钮 ──
                        VStack(spacing: Design.Spacing.sm) {
                            Button {
                                HapticManager.buttonTapped()
                                showEmojiPicker = true
                            } label: {
                                ZStack(alignment: .bottomTrailing) {
                                    AnimatedEmojiView(emoji: previewEmoji, size: 80, isAnimating: false)
                                        .frame(width: 96, height: 96)
                                        .background(Design.Colors.card)
                                        .clipShape(RoundedRectangle(cornerRadius: Design.Radius.md))
                                        .overlay(
                                            RoundedRectangle(cornerRadius: Design.Radius.md)
                                                .stroke(Design.Colors.accent.opacity(0.3), lineWidth: 1.5)
                                        )

                                    // 铅笔角标
                                    Image(systemName: "pencil.circle.fill")
                                        .font(.system(size: 22))
                                        .foregroundStyle(Design.Colors.accent)
                                        .background(Circle().fill(Design.Colors.background))
                                        .offset(x: 4, y: 4)
                                }
                            }
                            .buttonStyle(.plain)

                            Text("点击更换图标")
                                .font(Design.Fonts.label(size: 12))
                                .foregroundStyle(Design.Colors.textTertiary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.top, Design.Spacing.lg)

                        // ── 名称编辑 ──
                        VStack(alignment: .leading, spacing: Design.Spacing.sm) {
                            Text("技能名称")
                                .font(Design.Fonts.label())
                                .foregroundStyle(Design.Colors.textSecondary)
                            TextField("技能名称", text: $draftTitle)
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
                        .padding(.horizontal, Design.Spacing.md)

                        Spacer().frame(height: Design.Spacing.md)
                    }
                }
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                        .foregroundStyle(Design.Colors.textSecondary)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") { save() }
                        .fontWeight(.semibold)
                        .foregroundStyle(
                            draftTitle.trimmingCharacters(in: .whitespaces).isEmpty
                                ? Design.Colors.textTertiary
                                : Design.Colors.accent
                        )
                        .disabled(draftTitle.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .sheet(isPresented: $showEmojiPicker) {
                AnimatedEmojiPicker(selectedEmoji: $draftEmoji)
            }
            .onAppear {
                draftTitle = skill.title
                draftEmoji = skill.emoji
            }
        }
    }

    private func save() {
        let previousTitle = skill.title
        let trimmed = draftTitle.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }
        skill.title = trimmed
        skill.emoji = draftEmoji
        
        if previousTitle != trimmed {
            let descriptor = FetchDescriptor<WidgetConfig>(
                predicate: #Predicate { $0.boundSkillTitle == previousTitle }
            )
            if let linkedWidgets = try? modelContext.fetch(descriptor) {
                for widget in linkedWidgets {
                    widget.boundSkillTitle = trimmed
                }
            }
        }
        
        try? modelContext.save()
        if skill.isSessionActive {
            // Keep Live Activity title/icon in sync after editing.
            LiveActivityManager.shared.updateActivity(skill: skill)
        }
        HapticManager.sessionStart()
        dismiss()
    }
}
