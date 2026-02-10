import SwiftUI

/// The 2px breathing scan line at the top of the screen
struct ActivityPulse: View {
    let isActive: Bool
    @State private var opacity: Double = 0.3
    
    var body: some View {
        Rectangle()
            .fill(isActive ? Design.Colors.positive : Design.Colors.dotInactive)
            .frame(height: 2)
            .opacity(isActive ? opacity : 0.2)
            .animation(
                isActive
                    ? .easeInOut(duration: 2.0).repeatForever(autoreverses: true)
                    : .default,
                value: opacity
            )
            .onAppear {
                if isActive {
                    opacity = 1.0
                }
            }
            .onChange(of: isActive) { _, active in
                opacity = active ? 1.0 : 0.3
            }
    }
}

#Preview {
    VStack(spacing: 40) {
        ActivityPulse(isActive: true)
        ActivityPulse(isActive: false)
    }
    .padding()
    .background(Design.Colors.background)
}
