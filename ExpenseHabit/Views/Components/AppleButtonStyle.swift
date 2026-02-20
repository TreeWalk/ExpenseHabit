import SwiftUI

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
