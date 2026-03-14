import SwiftUI
#if canImport(Lottie)
import Lottie

// MARK: - Global Lottie Animation Cache
/// Caches parsed LottieAnimation objects in memory to avoid repeated JSON disk reads.
/// All emoji Lottie files are typically < 200KB and there are at most ~36 of them,
/// so holding them all in RAM costs < 10 MB total — well worth the latency win.
enum LottieAnimationCache {
    private static var cache: [String: LottieAnimation] = [:]
    private static let lock = NSLock()

    static func animation(named name: String) -> LottieAnimation? {
        lock.lock()
        defer { lock.unlock() }
        if let cached = cache[name] { return cached }
        guard let anim = LottieAnimation.named(name, bundle: .main) else { return nil }
        cache[name] = anim
        return anim
    }
    
    /// 后台预热所有已捆绑的 Lottie 动画 JSON，消除首次渲染延迟
    static func preheatAll() {
        let names = AnimatedEmojiView.allBundledAnimationNames
        DispatchQueue.global(qos: .utility).async {
            for name in names {
                _ = animation(named: name)
            }
        }
    }
}

// MARK: - UIViewRepresentable wrapper (compatible with Lottie 4.x)
private struct LottieWrapper: UIViewRepresentable {
    let name: String
    let loopMode: LottieLoopMode
    var isAnimating: Bool = true
    
    final class Coordinator {
        var currentAnimationName: String?
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeUIView(context: Context) -> LottieAnimationView {
        let view = LottieAnimationView()
        view.loopMode = loopMode
        view.contentMode = .scaleAspectFit
        view.clipsToBounds = true
        view.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        view.setContentCompressionResistancePriority(.defaultLow, for: .vertical)
        view.setContentHuggingPriority(.defaultLow, for: .horizontal)
        view.setContentHuggingPriority(.defaultLow, for: .vertical)
        applyAnimationIfNeeded(to: view, coordinator: context.coordinator)
        if isAnimating {
            view.play()
        } else {
            // Prefer the emoji's "rest" marker; many assets do not look right at progress 0.
            setStaticRestState(on: view)
            view.stop()
        }
        return view
    }

    func updateUIView(_ uiView: LottieAnimationView, context: Context) {
        applyAnimationIfNeeded(to: uiView, coordinator: context.coordinator)
        if isAnimating {
            if !uiView.isAnimationPlaying {
                uiView.play()
            }
        } else {
            if uiView.isAnimationPlaying {
                uiView.stop()
            }
            setStaticRestState(on: uiView)
        }
    }
    
    private func applyAnimationIfNeeded(to view: LottieAnimationView, coordinator: Coordinator) {
        guard coordinator.currentAnimationName != name else { return }
        // Use cached animation — avoids JSON parse on every new LottieAnimationView instance.
        view.animation = LottieAnimationCache.animation(named: name)
        coordinator.currentAnimationName = name
    }

    private func setStaticRestState(on view: LottieAnimationView) {
        guard let animation = view.animation else {
            view.currentProgress = 0
            return
        }

        let markerCandidates = ["rest", "Rest", "idle", "Idle", "start", "Start", "default", "Default"]
        for marker in markerCandidates {
            if let frame = animation.frameTime(forMarker: marker) {
                view.currentFrame = frame
                return
            }
        }

        // Fallback for animations that do not define "rest"
        view.currentProgress = 0
    }
}
#endif

// MARK: - EmojiLoopMode (cross-target typedef)
#if canImport(Lottie)
typealias EmojiLoopMode = LottieLoopMode
#else
enum EmojiLoopMode { case loop }
#endif

/// Displays an animated Noto Emoji (Lottie) when a bundled animation is available.
/// Falls back to a static `Text` view for emoji without a bundled animation.
///
/// Animated emoji assets are from Google's Noto Emoji Animation project,
/// licensed under CC BY 4.0 (https://creativecommons.org/licenses/by/4.0/).
struct AnimatedEmojiView: View {
    let emoji: String
    let size: CGFloat
    var loopMode: EmojiLoopMode = .loop
    /// Controls whether the animation plays. When false, a static first frame is shown.
    var isAnimating: Bool = true

    /// Maps emoji characters to bundled Lottie JSON filenames.
    /// Codepoints from https://googlefonts.github.io/noto-emoji-animation/
    private static let bundledAnimations: [String: String] = [
        "🎯": "emoji_1f3af",   // direct hit / target (default skill emoji)
        "🔥": "emoji_1f525",   // fire (enthusiast tier)
        "🌱": "emoji_1f331",   // seedling (explorer tier)
        "⚡": "emoji_26a1",    // lightning (practitioner tier)
        "✨": "emoji_2728",    // sparkles (empty state)
        "🌊": "emoji_1f30a",   // water wave (surfing / water sports)
        "🎾": "emoji_1f3be",   // tennis (racket sports)
        "🏕": "emoji_1f3d5",   // camping (outdoor)
        "⚽": "emoji_26bd",    // soccer ball
        "⚾": "emoji_26be",    // baseball
        "🥎": "emoji_1f94e",   // softball
        "🏸": "emoji_1f3f8",   // badminton
        "🥍": "emoji_1f94d",   // lacrosse
        "🏏": "emoji_1f3cf",   // cricket game
        "🏑": "emoji_1f3d1",   // field hockey
        "🏒": "emoji_1f3d2",   // ice hockey
        "🛼": "emoji_1f6fc",   // roller skates
        "⛳": "emoji_26f3",    // flag in hole
        "🥏": "emoji_1f94f",   // flying disc
        "🪃": "emoji_1fa83",   // boomerang
        "🪁": "emoji_1fa81",   // kite
        "🎣": "emoji_1f3a3",   // fishing pole
        "🥋": "emoji_1f94b",   // martial arts uniform
        "🎱": "emoji_1f3b1",   // 8-ball
        "🏓": "emoji_1f3d3",   // ping pong
        "🎳": "emoji_1f3b3",   // bowling
        "🎰": "emoji_1f3b0",   // slot machine
        "🪄": "emoji_1fa84",   // wand
        "📸": "emoji_1f4f8",   // camera with flash
        "🎷": "emoji_1f3b7",   // saxophone
        "🎺": "emoji_1f3ba",   // trumpet
        "🎻": "emoji_1f3bb",   // violin
        "🪉": "emoji_1fa89",   // harp
        "🥁": "emoji_1f941",   // drum
        "🪇": "emoji_1fa87",   // maracas
        "🎬": "emoji_1f3ac",   // clapper board
    ]

    private static let availableAnimationNames: Set<String> = {
        Set(
            bundledAnimations.values.filter { name in
                Bundle.main.url(forResource: name, withExtension: "json") != nil
            }
        )
    }()
    
    /// 暴露所有可用动画文件名，供 LottieAnimationCache.preheatAll() 使用
    static var allBundledAnimationNames: [String] {
        Array(availableAnimationNames)
    }
    
    static func hasBundledAnimation(named name: String) -> Bool {
        availableAnimationNames.contains(name)
    }
    
    /// Returns true if the given emoji character has a bundled Lottie animation.
    static func hasAnimation(for emoji: String) -> Bool {
        let key = normalizedEmojiKey(emoji)
        guard let name = bundledAnimations[key] else { return false }
        return hasBundledAnimation(named: name)
    }

    private static func normalizedEmojiKey(_ value: String) -> String {
        value
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "\u{FE0F}", with: "")
            .replacingOccurrences(of: "\u{FE0E}", with: "")
    }
    
    private var animationName: String? {
        let key = Self.normalizedEmojiKey(emoji)
        guard let name = Self.bundledAnimations[key] else { return nil }
        guard Self.hasBundledAnimation(named: name) else { return nil }
        return name
    }

    var body: some View {
        #if canImport(Lottie)
        if let name = animationName {
            LottieWrapper(name: name, loopMode: loopMode, isAnimating: isAnimating)
                .frame(width: size, height: size)
                .id("\(emoji)|\(name)")
        } else {
            fallbackEmoji
        }
        #else
        fallbackEmoji
        #endif
    }

    private var fallbackEmoji: some View {
        Text(emoji)
            .font(.system(size: size * 0.78))
            .frame(width: size, height: size)
    }
}

#Preview {
    VStack(spacing: 16) {
        AnimatedEmojiView(emoji: "🔥", size: 64, isAnimating: true)
        AnimatedEmojiView(emoji: "🎯", size: 64, isAnimating: false)
        AnimatedEmojiView(emoji: "🌱", size: 48, isAnimating: true)
        AnimatedEmojiView(emoji: "⚡️", size: 48, isAnimating: false)
        AnimatedEmojiView(emoji: "📷", size: 48) // fallback example
    }
}

// MARK: - FluidIconContainer
/// 高级流体图标容器：支持 3D 悬浮倾斜、呼吸光晕、以及连续漂浮动效
struct FluidIconContainer: View {
    let emoji: String
    let isActive: Bool
    let isPaused: Bool
    let themeColor: Color
    let size: CGFloat
    let onTap: () -> Void
    
    // 3D 倾斜状态
    @State private var dragOffset: CGSize = .zero
    @State private var isPressed: Bool = false
    /// 首帧延迟：等第一帧渲染完毕后再开启复杂动画，避免首次进入卡顿
    @State private var hasAppeared: Bool = false
    
    // 动画常量
    private let maxTilt: CGFloat = 20.0
    private let maxTension: Double = 15.0
    
    var body: some View {
        // 首帧完毕前直接展示静态图标，不触发 PhaseAnimator 与光晕
        if !hasAppeared {
            AnimatedEmojiView(emoji: emoji, size: size, isAnimating: false)
                .onAppear {
                    // 延迟一帧再开启动画层，确保首屏渲染极为流畅
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                        withAnimation(.easeOut(duration: 0.3)) {
                            hasAppeared = true
                        }
                    }
                }
        } else if #available(iOS 17.0, *) {
            // 利用 PhaseAnimator 创造连续漂浮的呼吸感 (仅在进行中且未暂停时触发)
            PhaseAnimator([false, true], trigger: isActive && !isPaused) { phase in
                mainContent(phase: phase)
            } animation: { _ in
                // 平缓的仿生理呼吸曲线
                .easeInOut(duration: 2.5)
            }
        } else {
            mainContent(phase: false)
        }
    }
    
    @ViewBuilder
    private func mainContent(phase: Bool) -> some View {
        let isFloating = isActive && !isPaused
        let floatOffset = isFloating ? (phase ? -6.0 : 6.0) : 0.0
        let floatScale = isFloating ? (phase ? 1.02 : 0.98) : 1.0
        
        AnimatedEmojiView(emoji: emoji, size: size, isAnimating: isFloating)
            // 核心动画图层
            .scaleEffect(isPressed ? 0.88 : floatScale)
            .offset(y: floatOffset)
            
            // 3D 触控倾斜逻辑
            .rotation3DEffect(
                .degrees(isPressed ? maxTension : 0),
                axis: (x: -dragOffset.height, y: dragOffset.width, z: 0),
                perspective: 0.8
            )
            .animation(.spring(response: 0.3, dampingFraction: 0.5, blendDuration: 0), value: isPressed)
            .animation(.spring(response: 0.4, dampingFraction: 0.5), value: dragOffset)
            
            // 自适应环境光晕
            .background(
                Circle()
                    .fill(themeColor)
                    .frame(width: size, height: size)
                    .blur(radius: isFloating ? (phase ? 28 : 20) : 0)
                    .opacity(isFloating ? (phase ? 0.4 : 0.2) : 0)
                    .scaleEffect(isFloating ? (phase ? 1.25 : 0.95) : 0.8)
                    .offset(y: floatOffset)
                    // 对光晕层单独开启硬件加速，避免影响包含 UIViewRepresentable 的主视图
                    .drawingGroup()
            )
            
            // 手势接管
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        let w = size
                        let h = size
                        let rawX = (value.location.x - w/2) / (w/2)
                        let rawY = (value.location.y - h/2) / (h/2)
                        // 限制最大倾斜比例
                        let clampedX = max(-1, min(1, rawX))
                        let clampedY = max(-1, min(1, rawY))
                        
                        dragOffset = CGSize(width: clampedX * maxTilt, height: clampedY * maxTilt)
                        isPressed = true
                    }
                    .onEnded { _ in
                        dragOffset = .zero
                        isPressed = false
                        // 触发点击回调
                        onTap()
                        HapticManager.buttonTapped()
                    }
            )
    }
}

// MARK: - HeroTransition
/// 条件性的 iOS 18 英雄缩放动画 (Hero Zoom) 封装
/// 如果系统版本低于 iOS 18，将回退到默认的 push 动画
extension View {
    @ViewBuilder
    func heroZoomDestination<ID: Hashable>(id: ID, in namespace: Namespace.ID) -> some View {
        if #available(iOS 18.0, *) {
            self.navigationTransition(.zoom(sourceID: id, in: namespace))
        } else {
            self
        }
    }
    
    @ViewBuilder
    func heroZoomSource<ID: Hashable>(id: ID, in namespace: Namespace.ID) -> some View {
        if #available(iOS 18.0, *) {
            self.matchedTransitionSource(id: id, in: namespace)
        } else {
            self
        }
    }
}
