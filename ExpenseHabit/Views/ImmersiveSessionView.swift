import SwiftUI
import SwiftData

/// 沉浸式练习视图 — 灵感来自 Apple Workout App
/// 去除所有干扰，只保留核心指标和必要控制
struct ImmersiveSessionView: View {
    @Bindable var skill: Hobby
    @Environment(\.dismiss) private var dismiss
    
    @State private var currentTime = Date()
    @State private var timer: Timer?
    @State private var showEndRating = false
    @State private var sessionConfirmed = false
    @State private var glowPhase: CGFloat = 0
    @State private var appearAnimation = false
    /// CPH drop captured the moment session ends
    @State private var lastSessionDrop: Double? = nil
    
    // MARK: - Computed
    
    private var shouldTick: Bool {
        skill.isSessionActive && !skill.isPaused && !showEndRating
    }
    
    private var realtimeCPH: Double {
        skill.realtimeCPH(at: currentTime)
    }
    
    private var sessionElapsedString: String {
        guard skill.isSessionActive else { return "00:00" }
        let elapsed = skill.sessionElapsed(at: currentTime)
        return formatDuration(elapsed)
    }
    
    private var totalElapsedString: String {
        if skill.isSessionActive {
            let total = skill.totalSeconds + skill.sessionElapsed(at: currentTime)
            return formatDuration(total)
        }
        return formatDuration(skill.totalSeconds)
    }
    
    // MARK: - Body
    
    var body: some View {
        ZStack {
            // Deep immersive background
            backgroundLayer
            
            // Main content
            VStack(spacing: 0) {
                // Top safe area spacer + close hint
                topBar
                
                Spacer()
                
                // Core metrics
                metricsSection
                
                Spacer()
                
                // Controls
                controlsSection
                    .padding(.bottom, 20)
            }
            .padding(.horizontal, Design.Spacing.lg)
        }
        .statusBarHidden(true)
        .persistentSystemOverlays(.hidden)
        .opacity(appearAnimation ? 1 : 0)
        .onAppear {
            withAnimation(.easeOut(duration: 0.6)) {
                appearAnimation = true
            }
            updateTimerState()
            startGlowAnimation()
        }
        .onChange(of: shouldTick) { _, _ in
            updateTimerState()
        }
        .onDisappear {
            stopTimer()
        }
        .sheet(isPresented: $showEndRating, onDismiss: {
            if sessionConfirmed {
                // User confirmed — session already ended, dismiss immersive view
                dismiss()
            } else {
                // User cancelled — resume session
                if skill.isSessionActive && skill.isPaused {
                    skill.resumeSession()
                }
                updateTimerState()
            }
            sessionConfirmed = false
        }) {
            UpdateEnjoymentSheet(skill: skill, sessionDrop: lastSessionDrop) {
                // onEndSession: finalize the session
                self.sessionConfirmed = true
                skill.endSession()
                HapticManager.sessionEnd(crossedThreshold: false)
                LiveActivityManager.shared.endActivity(skill: skill)
                stopTimer()
            }
        }
    }
    
    // MARK: - Background
    
    private var backgroundLayer: some View {
        ZStack {
            // Base: deep dark
            Color.black
                .ignoresSafeArea()
            
            // Ambient glow behind emoji area
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            Design.Colors.accent.opacity(skill.isPaused ? 0.05 : 0.15),
                            Design.Colors.accent.opacity(0.05),
                            Color.clear
                        ],
                        center: .center,
                        startRadius: 20,
                        endRadius: 200
                    )
                )
                .frame(width: 400, height: 400)
                .scaleEffect(glowPhase)
                .offset(y: -80)
                .blur(radius: 30)
            
            // Secondary warm glow
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            Design.Colors.positive.opacity(skill.isPaused ? 0.02 : 0.08),
                            Color.clear
                        ],
                        center: .center,
                        startRadius: 10,
                        endRadius: 150
                    )
                )
                .frame(width: 300, height: 300)
                .scaleEffect(1.2 - (glowPhase - 1.0) * 0.5)
                .offset(y: -60)
                .blur(radius: 40)
        }
    }
    
    // MARK: - Top Bar
    
    private var topBar: some View {
        HStack {
            Spacer()
            // Minimal close/minimize button
            Button {
                HapticManager.buttonTapped()
                dismiss()
            } label: {
                Image(systemName: "chevron.down.circle.fill")
                    .font(.system(size: 28))
                    .symbolRenderingMode(.hierarchical)
                    .foregroundStyle(.white.opacity(0.4))
            }
        }
        .padding(.top, 8)
    }
    
    // MARK: - Metrics
    
    private var metricsSection: some View {
        VStack(spacing: Design.Spacing.xl) {
            // Breathing Emoji with glow ring
            ZStack {
                // Glow ring
                Circle()
                    .stroke(
                        Design.Colors.accent.opacity(skill.isPaused ? 0.1 : 0.3),
                        lineWidth: 2
                    )
                    .frame(width: 110, height: 110)
                    .scaleEffect(glowPhase)
                
                Circle()
                    .stroke(
                        Design.Colors.accent.opacity(skill.isPaused ? 0.05 : 0.15),
                        lineWidth: 1
                    )
                    .frame(width: 130, height: 130)
                    .scaleEffect(1.2 - (glowPhase - 1.0) * 0.3)
                
                AnimatedEmojiView(
                    emoji: skill.displayEmoji,
                    size: 80,
                    isAnimating: skill.isSessionActive && !skill.isPaused
                )
                .activeEmojiBreathe(skill.isSessionActive && !skill.isPaused)
            }
            
            // Skill name
            Text(skill.title)
                .font(Design.Fonts.label(size: 14))
                .foregroundStyle(.white.opacity(0.5))
                .tracking(2)
                .textCase(.uppercase)
            
            // CPH — Hero number
            VStack(spacing: 6) {
                Text("COST PER HOUR")
                    .font(Design.Fonts.label(size: 10))
                    .foregroundStyle(.white.opacity(0.3))
                    .tracking(3)
                
                RollingNumberView(
                    value: realtimeCPH,
                    font: Design.Fonts.zenNumber(size: 58),
                    color: .white
                )
            }
            
            // Session timer — large monospaced
            VStack(spacing: 4) {
                Text(sessionElapsedString)
                    .font(.system(size: 44, weight: .light, design: .monospaced))
                    .foregroundStyle(.white.opacity(0.9))
                    .monospacedDigit()
                
                Text("本次时长")
                    .font(Design.Fonts.label(size: 11))
                    .foregroundStyle(.white.opacity(0.3))
            }
            
            // Enjoyment indicator — compact
            HStack(spacing: 8) {
                WeightIndicator(valueIndex: skill.valueIndex)
                Text("激情 \(skill.valueIndex)/10")
                    .font(Design.Fonts.label(size: 11))
                    .foregroundStyle(.white.opacity(0.4))
            }
            
            // Total time invested
            HStack(spacing: 6) {
                Image(systemName: "clock")
                    .font(.system(size: 11))
                    .foregroundStyle(.white.opacity(0.25))
                Text("累计 \(totalElapsedString)")
                    .font(Design.Fonts.label(size: 12))
                    .foregroundStyle(.white.opacity(0.3))
                    .monospacedDigit()
            }
            
            // Paused indicator
            if skill.isPaused {
                HStack(spacing: 6) {
                    Circle()
                        .fill(Design.Colors.yellowWarning.opacity(0.8))
                        .frame(width: 6, height: 6)
                    Text("已暂停")
                        .font(Design.Fonts.label(size: 13))
                        .foregroundStyle(Design.Colors.yellowWarning.opacity(0.8))
                }
                .transition(.opacity.combined(with: .scale(scale: 0.8)))
            }
        }
    }
    
    // MARK: - Controls
    
    private var controlsSection: some View {
        VStack(spacing: Design.Spacing.md) {
            // Pause / Resume
            Button(action: togglePause) {
                HStack(spacing: 10) {
                    Image(systemName: skill.isPaused ? "play.fill" : "pause.fill")
                        .font(.system(size: 18, weight: .bold))
                    Text(skill.isPaused ? AppLocale.text(zhHans: "继续", en: "Resume") : AppLocale.text(zhHans: "暂停", en: "Pause"))
                        .font(Design.Fonts.cardTitle(size: 17))
                }
                .foregroundStyle(skill.isPaused ? .black : .white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(
                    Capsule()
                        .fill(skill.isPaused ? Color.white : Color.white.opacity(0.15))
                )
                .overlay(
                    Capsule()
                        .stroke(.white.opacity(skill.isPaused ? 0 : 0.2), lineWidth: 1)
                )
            }
            .appleButtonStyle()
            
            // Finish
            Button(action: finishSession) {
                HStack(spacing: 10) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 18, weight: .bold))
                    Text(AppLocale.text(zhHans: "完成练习", en: "Finish session"))
                        .font(Design.Fonts.cardTitle(size: 17))
                }
                .foregroundStyle(Design.Colors.positive)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(
                    Capsule()
                        .fill(Design.Colors.positive.opacity(0.15))
                )
                .overlay(
                    Capsule()
                        .stroke(Design.Colors.positive.opacity(0.3), lineWidth: 1)
                )
            }
            .appleButtonStyle()
        }
        .padding(.horizontal, Design.Spacing.md)
    }
    
    // MARK: - Actions
    
    private func togglePause() {
        HapticManager.buttonTapped()
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            if skill.isPaused {
                skill.resumeSession()
            } else {
                skill.pauseSession()
            }
        }
        updateTimerState()
        LiveActivityManager.shared.updateActivity(skill: skill)
    }
    
    private func finishSession() {
        HapticManager.buttonTapped()
        // Capture the drop BEFORE ending (realtimeCPH is still valid at this moment)
        let rawDrop = skill.cph - realtimeCPH
        lastSessionDrop = (rawDrop.isFinite && rawDrop > 0) ? rawDrop : nil
        // Pause session — finalized only when user confirms on the rating sheet
        skill.pauseSession()
        stopTimer()
        sessionConfirmed = false
        showEndRating = true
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
    
    private func startGlowAnimation() {
        glowPhase = 1.0
        withAnimation(
            .easeInOut(duration: 3.0)
            .repeatForever(autoreverses: true)
        ) {
            glowPhase = 1.15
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
