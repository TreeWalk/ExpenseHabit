import SwiftUI
import SwiftData
import ActivityKit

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
    @State private var showEditInfo = false  // 编辑名称 + emoji
    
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
                    
                    // 主 Emoji (伴随呼吸脉冲) — Noto Animated Emoji
                    // 点击可以更换图标
                    Button {
                        HapticManager.buttonTapped()
                        showEditInfo = true
                    } label: {
                        AnimatedEmojiView(emoji: hobby.displayEmoji, size: 72,
                                          isAnimating: hobby.isSessionActive && !hobby.isPaused)
                            .activeEmojiBreathe(hobby.isSessionActive)
                    }
                    .buttonStyle(.plain)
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
                    
                    // 暂停/恢复按钮（仅在计时中显示）
                    if hobby.isSessionActive {
                        Button(action: togglePause) {
                            HStack(spacing: 8) {
                                Image(systemName: hobby.isPaused ? "play.fill" : "pause.fill")
                                    .font(.system(size: 14, weight: .bold))
                                Text(hobby.isPaused ? "继续 (Resume)" : "暂停 (Pause)")
                                    .font(Design.Fonts.cardTitle(size: 14))
                            }
                            .foregroundStyle(hobby.isPaused ? Design.Colors.accent : Design.Colors.textSecondary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, Design.Spacing.sm)
                            .background(
                                RoundedRectangle(cornerRadius: Design.Radius.md)
                                    .stroke(hobby.isPaused ? Design.Colors.accent : Design.Colors.cardBorder, lineWidth: 1.5)
                            )
                        }
                        .appleButtonStyle()
                        .padding(.horizontal, Design.Spacing.md)
                        
                        Spacer().frame(height: Design.Spacing.sm)
                    }
                    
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
            // 左侧：简单编辑按鈕
            ToolbarItem(placement: .topBarLeading) {
                Button {
                    HapticManager.buttonTapped()
                    showEditInfo = true
                } label: {
                    Image(systemName: "pencil")
                        .foregroundStyle(Design.Colors.textSecondary)
                }
            }
            // 右侧：添加资产菜单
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
        .sheet(isPresented: $showEditInfo) {
            HobbyEditSheet(hobby: hobby)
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
                        LiveActivityManager.shared.endActivity(hobby: hobby)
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
                NavigationLink(destination: HardAssetListView(hobby: hobby)) {
                    HStack {
                        Image(systemName: "cube.fill")
                            .font(.system(size: 12))
                            .foregroundStyle(Design.Colors.accent)
                        Text("硬资产 · 器材")
                            .font(Design.Fonts.label())
                            .foregroundStyle(Design.Colors.textSecondary)
                        Image(systemName: "chevron.right")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundStyle(Design.Colors.textTertiary)
                        Spacer()
                        Text("总投入 ¥\(String(format: "%.0f", hobby.totalCost))")
                            .font(Design.Fonts.label(size: 12))
                            .foregroundStyle(Design.Colors.textTertiary)
                            .monospacedDigit()
                    }
                }
                .buttonStyle(.plain)
                
                if hobby.hardAssets.isEmpty {
                    emptyAssetHint(text: "还没有器材，点击右上角 + 添加", icon: "cube")
                } else {
                    ForEach(hobby.hardAssets.sorted(by: { $0.purchaseDate > $1.purchaseDate }).prefix(5)) { asset in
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
                NavigationLink(destination: SoftAssetListView(hobby: hobby)) {
                    HStack {
                        Image(systemName: "clock.fill")
                            .font(.system(size: 12))
                            .foregroundStyle(Design.Colors.positive)
                        Text("软资产 · 时间经历")
                            .font(Design.Fonts.label())
                            .foregroundStyle(Design.Colors.textSecondary)
                        Image(systemName: "chevron.right")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundStyle(Design.Colors.textTertiary)
                        Spacer()
                        Text("总时长 \(String(format: "%.1f", hobby.totalHours))h")
                            .font(Design.Fonts.label(size: 12))
                            .foregroundStyle(Design.Colors.textTertiary)
                            .monospacedDigit()
                    }
                }
                .buttonStyle(.plain)
                
                if hobby.softAssets.isEmpty {
                    emptyAssetHint(text: "开始计时或手动补录时间", icon: "clock")
                } else {
                    ForEach(hobby.softAssets.sorted(by: { $0.date > $1.date }).prefix(10)) { asset in
                        HStack {
                            Text(asset.title.isEmpty ? "计时练习" : asset.title)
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
            // Start Live Activity
            LiveActivityManager.shared.startActivity(hobby: hobby)
        }
    }
    
    private func togglePause() {
        HapticManager.buttonTapped()
        if hobby.isPaused {
            hobby.resumeSession()
        } else {
            hobby.pauseSession()
        }
        // Update Live Activity state
        LiveActivityManager.shared.updateActivity(hobby: hobby)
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
import SwiftUI
import SwiftData

/// 沉浸式硬资产(器材)清单管理页
struct HardAssetListView: View {
    @Bindable var hobby: Hobby
    @Environment(\.modelContext) private var modelContext
    
    // Sort descriptor inside standard View is somewhat hard to inject into @Query when filtering by a relation.
    // Instead we can just sort the relationship array locally as it's not massive.
    private var sortedAssets: [HardAsset] {
        hobby.hardAssets.sorted { $0.purchaseDate > $1.purchaseDate }
    }
    
    var body: some View {
        ZStack {
            Design.Colors.background
                .ignoresSafeArea()
            
            if hobby.hardAssets.isEmpty {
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
                            Text("¥\(String(format: "%.2f", hobby.totalCost))")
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
        .navigationTitle("器材详情")
        .navigationBarTitleDisplayMode(.inline)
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
        withAnimation {
            for index in offsets {
                let asset = sortedAssets[index]
                if let idx = hobby.hardAssets.firstIndex(where: { $0.id == asset.id }) {
                    let removedAsset = hobby.hardAssets.remove(at: idx)
                    modelContext.delete(removedAsset)
                }
            }
        }
    }
}
import SwiftUI
import SwiftData

/// 沉浸式软资产(时间经过)清单管理页
struct SoftAssetListView: View {
    @Bindable var hobby: Hobby
    @Environment(\.modelContext) private var modelContext
    
    private var sortedAssets: [SoftAsset] {
        hobby.softAssets.sorted { $0.date > $1.date }
    }
    
    var body: some View {
        ZStack {
            Design.Colors.background
                .ignoresSafeArea()
            
            if hobby.softAssets.isEmpty {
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
                            Text("\(String(format: "%.1f", hobby.totalHours)) h")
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
                                    Text(asset.title.isEmpty ? "计时练习" : asset.title)
                                        .font(Design.Fonts.cardTitle(size: 16))
                                        .foregroundStyle(Design.Colors.textPrimary)
                                    Spacer()
                                    Text(asset.durationFormatted)
                                        .font(Design.Fonts.delta(size: 16))
                                        .foregroundStyle(Design.Colors.positive)
                                        .monospacedDigit()
                                }
                                
                                Text(asset.date.formatted(date: .abbreviated, time: .shortened))
                                    .font(Design.Fonts.label(size: 13))
                                    .foregroundStyle(Design.Colors.textTertiary)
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
        .navigationTitle("时间经历")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private var emptyState: some View {
        VStack(spacing: Design.Spacing.md) {
            Image(systemName: "clock")
                .font(.system(size: 48))
                .foregroundStyle(Design.Colors.textTertiary)
            Text("暂无记录")
                .font(Design.Fonts.cardTitle(size: 16))
                .foregroundStyle(Design.Colors.textSecondary)
            Text("该爱好还没有开始计时或上传过耗时")
                .font(Design.Fonts.label(size: 13))
                .foregroundStyle(Design.Colors.textTertiary)
        }
    }
    
    private func deleteAssets(offsets: IndexSet) {
        withAnimation {
            for index in offsets {
                let asset = sortedAssets[index]
                if let idx = hobby.softAssets.firstIndex(where: { $0.id == asset.id }) {
                    let removedAsset = hobby.softAssets.remove(at: idx)
                    modelContext.delete(removedAsset)
                }
            }
        }
    }
}

// MARK: - Hobby Edit Sheet

/// 编辑爱好的名称和 Emoji 图标
struct HobbyEditSheet: View {
    @Bindable var hobby: Hobby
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
                                    AnimatedEmojiView(emoji: previewEmoji, size: 80)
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
                            Text("爱好名称")
                                .font(Design.Fonts.label())
                                .foregroundStyle(Design.Colors.textSecondary)
                            TextField("爱好名称", text: $draftTitle)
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
            .navigationTitle("编辑爱好")
            .navigationBarTitleDisplayMode(.inline)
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
                draftTitle = hobby.title
                draftEmoji = hobby.emoji
            }
        }
    }

    private func save() {
        let previousTitle = hobby.title
        let trimmed = draftTitle.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }
        hobby.title = trimmed
        hobby.emoji = draftEmoji
        
        if previousTitle != trimmed {
            let descriptor = FetchDescriptor<WidgetConfig>(
                predicate: #Predicate { $0.boundHobbyTitle == previousTitle }
            )
            if let linkedWidgets = try? modelContext.fetch(descriptor) {
                for widget in linkedWidgets {
                    widget.boundHobbyTitle = trimmed
                }
            }
        }
        
        try? modelContext.save()
        if hobby.isSessionActive {
            // Keep Live Activity title/icon in sync after editing.
            LiveActivityManager.shared.updateActivity(hobby: hobby)
        }
        HapticManager.sessionStart()
        dismiss()
    }
}
