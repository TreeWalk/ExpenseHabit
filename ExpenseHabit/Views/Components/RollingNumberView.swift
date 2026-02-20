import SwiftUI

/// Animated rolling number display for CPH — the "Zen Number"
struct RollingNumberView: View {
    let value: Double
    let prefix: String
    let font: Font
    let color: Color
    
    init(
        value: Double,
        prefix: String = "¥",
        font: Font = Design.Fonts.zenNumber(),
        color: Color = Design.Colors.textPrimary
    ) {
        self.value = value
        self.prefix = prefix
        self.font = font
        self.color = color
    }
    
    var body: some View {
        let displayValue = value.isInfinite ? 0 : value
        let formatted = String(format: "%.2f", displayValue)
        
        HStack(spacing: 0) {
            Text(prefix)
                .font(font)
                .foregroundStyle(Design.Colors.textSecondary)
            
            Text(formatted)
                .font(font)
                .foregroundStyle(color)
                .contentTransition(.numericText(value: displayValue))
                .animation(.spring(response: 0.3, dampingFraction: 0.7), value: formatted)
        }
        .monospacedDigit()
    }
}

/// Smaller rolling number for delta values
struct DeltaNumberView: View {
    let value: Double
    let showArrow: Bool
    
    var body: some View {
        let displayValue = value.isInfinite || value.isNaN ? 0 : value
        
        HStack(spacing: 4) {
            if showArrow && displayValue > 0 {
                Image(systemName: "arrow.down")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(Design.Colors.positive)
            }
            Text("¥ \(String(format: "%.2f", displayValue))")
                .font(Design.Fonts.delta())
                .foregroundStyle(displayValue > 0 ? Design.Colors.positive : Design.Colors.textSecondary)
                .contentTransition(.numericText(value: displayValue))
                .animation(.spring(response: 0.3, dampingFraction: 0.7), value: displayValue)
                .monospacedDigit()
        }
    }
}

#Preview {
    VStack(spacing: 30) {
        RollingNumberView(value: 124.85)
        DeltaNumberView(value: 12.50, showArrow: true)
    }
    .padding()
    .background(Design.Colors.background)
}

/// A shared button style that provides a subtle "bouncy" or "Apple-like" interactive feel
struct AppleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
            .opacity(configuration.isPressed ? 0.85 : 1.0)
            .animation(.interactiveSpring(response: 0.2, dampingFraction: 0.6, blendDuration: 0.1), value: configuration.isPressed)
    }
}

extension View {
    /// Applies the standard bouncy Apple-like button style to this view.
    func appleButtonStyle() -> some View {
        self.buttonStyle(AppleButtonStyle())
    }
}
import SwiftUI

/// A view modifier that applies a subtle "breathing" or "bouncing" animation when a session is active.
struct ActiveEmojiModifier: ViewModifier {
    let isActive: Bool
    
    @State private var isAnimating: Bool = false
    
    func body(content: Content) -> some View {
        content
            .scaleEffect(isAnimating ? 1.15 : 1.0)
            .offset(y: isAnimating ? -4 : 0)
            .animation(
                isActive
                ? Animation.easeInOut(duration: 0.8).repeatForever(autoreverses: true)
                : .default,
                value: isAnimating
            )
            .onChange(of: isActive, initial: true) { _, newValue in
                if newValue {
                    isAnimating = true
                } else {
                    isAnimating = false
                }
            }
    }
}

extension View {
    /// Makes the view (usually an Emoji Text) gently bounce/breathe if `isActive` is true.
    func activeEmojiBreathe(_ isActive: Bool) -> some View {
        self.modifier(ActiveEmojiModifier(isActive: isActive))
    }
}
import SwiftUI

struct Particle: Identifiable {
    let id = UUID()
    var xOffset: CGFloat
    var yOffset: CGFloat
    var scale: CGFloat
    var opacity: Double
    var rotation: Double
}

/// A view that emits a burst of emojis or particles when triggered.
struct ParticleBurstView: View {
    let emoji: String
    @Binding var isTriggered: Bool
    
    @State private var particles: [Particle] = []
    
    // Customize the spread and count
    let count = 6
    
    var body: some View {
        ZStack {
            ForEach(particles) { particle in
                Text(emoji)
                    .font(.system(size: 24))
                    .scaleEffect(particle.scale)
                    .rotationEffect(.degrees(particle.rotation))
                    .offset(x: particle.xOffset, y: particle.yOffset)
                    .opacity(particle.opacity)
            }
        }
        .onChange(of: isTriggered) { _, triggered in
            if triggered {
                fireParticles()
                
                // Automatically reset the trigger after animation finishes
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                    isTriggered = false
                    particles.removeAll()
                }
            }
        }
    }
    
    private func fireParticles() {
        // Initial state: grouped exactly at center, tiny and fully transparent
        particles = (0..<count).map { _ in
            Particle(xOffset: 0, yOffset: 0, scale: 0.1, opacity: 1.0, rotation: 0)
        }
        
        // After a tiny delay, explode outwards
        withAnimation(.easeOut(duration: 1.0)) {
            for i in 0..<particles.count {
                let randomX = CGFloat.random(in: -80...80)
                // Prefer exploding upwards then falling down, so negative Y at first
                let randomY = CGFloat.random(in: -120...(-40))
                let randomRotation = Double.random(in: -180...180)
                
                particles[i].xOffset = randomX
                particles[i].yOffset = randomY
                particles[i].scale = CGFloat.random(in: 0.8...1.5)
                particles[i].rotation = randomRotation
            }
        }
        
        // Fade out slightly later
        withAnimation(.easeIn(duration: 0.5).delay(0.5)) {
            for i in 0..<particles.count {
                particles[i].opacity = 0
                // simulate gravity dropping them down slightly
                particles[i].yOffset += 40 
            }
        }
    }
}
