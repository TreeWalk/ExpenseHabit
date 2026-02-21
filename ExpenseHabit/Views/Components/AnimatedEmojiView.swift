import SwiftUI
#if canImport(Lottie)
import Lottie

// MARK: - UIViewRepresentable wrapper (compatible with Lottie 4.x)
private struct LottieWrapper: UIViewRepresentable {
    let name: String
    let loopMode: LottieLoopMode

    func makeUIView(context: Context) -> LottieAnimationView {
        let view = LottieAnimationView(name: name, bundle: .main)
        view.loopMode = loopMode
        view.contentMode = .scaleAspectFit
        view.clipsToBounds = true
        view.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        view.setContentCompressionResistancePriority(.defaultLow, for: .vertical)
        view.setContentHuggingPriority(.defaultLow, for: .horizontal)
        view.setContentHuggingPriority(.defaultLow, for: .vertical)
        view.play()
        return view
    }

    func updateUIView(_ uiView: LottieAnimationView, context: Context) {
        if !uiView.isAnimationPlaying {
            uiView.play()
        }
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

    /// Maps emoji characters to bundled Lottie JSON filenames.
    /// Codepoints from https://googlefonts.github.io/noto-emoji-animation/
    private static let bundledAnimations: [String: String] = [
        "🎯": "emoji_1f3af",   // direct hit / target (default hobby emoji)
        "🔥": "emoji_1f525",   // fire (enthusiast tier)
        "🌱": "emoji_1f331",   // seedling (explorer tier)
        "⚡": "emoji_26a1",    // lightning (practitioner tier)
        "⚡️": "emoji_26a1",   // lightning with variation selector
        "✨": "emoji_2728",    // sparkles (empty state)
        "🌊": "emoji_1f30a",   // water wave (surfing / water sports)
        "🎾": "emoji_1f3be",   // tennis (racket sports)
        "🏕": "emoji_1f3d5",   // camping (outdoor)
        "⭐": "emoji_2b50",   // star ← handwritten Lottie JSON
        "⭐️": "emoji_2b50",  // star with variation selector
    ]

    private var animationName: String? {
        Self.bundledAnimations[emoji]
    }

    var body: some View {
        if emoji == "⭐_native" {
            StarEmojiView(size: size)
        } else if emoji == "🔥_native" {
            FireEmojiView(size: size)
        } else {
            #if canImport(Lottie)
            if let name = animationName,
               Bundle.main.url(forResource: name, withExtension: "json") != nil {
                LottieWrapper(name: name, loopMode: loopMode)
                    .frame(width: size, height: size)
            } else {
                fallbackEmoji
            }
            #else
            fallbackEmoji
            #endif
        }
    }

    private var fallbackEmoji: some View {
        Text(emoji)
            .font(.system(size: size * 0.78))
            .frame(width: size, height: size)
    }
}

#Preview {
    VStack(spacing: 16) {
        AnimatedEmojiView(emoji: "🔥", size: 64)
        AnimatedEmojiView(emoji: "🎯", size: 64)
        AnimatedEmojiView(emoji: "🌱", size: 48)
        AnimatedEmojiView(emoji: "⚡️", size: 48)
        AnimatedEmojiView(emoji: "📷", size: 48) // fallback example
    }
    .padding()
}
