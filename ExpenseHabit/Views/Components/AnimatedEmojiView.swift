import SwiftUI
#if canImport(Lottie)
import Lottie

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
            // Show first frame (static)
            view.currentProgress = 0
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
                uiView.currentProgress = 0
            }
        }
    }
    
    private func applyAnimationIfNeeded(to view: LottieAnimationView, coordinator: Coordinator) {
        guard coordinator.currentAnimationName != name else { return }
        view.animation = LottieAnimation.named(name, bundle: .main)
        coordinator.currentAnimationName = name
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
        "⚡️": "emoji_26a1",   // lightning with variation selector
        "✨": "emoji_2728",    // sparkles (empty state)
        "🌊": "emoji_1f30a",   // water wave (surfing / water sports)
        "🎾": "emoji_1f3be",   // tennis (racket sports)
        "🏕": "emoji_1f3d5",   // camping (outdoor)
    ]

    private static let availableAnimationNames: Set<String> = {
        Set(
            bundledAnimations.values.filter { name in
                Bundle.main.url(forResource: name, withExtension: "json") != nil
            }
        )
    }()
    
    static func hasBundledAnimation(named name: String) -> Bool {
        availableAnimationNames.contains(name)
    }
    
    private var animationName: String? {
        guard let name = Self.bundledAnimations[emoji] else { return nil }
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
    .padding()
}
