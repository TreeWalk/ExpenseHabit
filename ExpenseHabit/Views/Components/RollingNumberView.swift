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
                .animation(.easeInOut(duration: 0.3), value: formatted)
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
                .animation(.easeInOut(duration: 0.3), value: displayValue)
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
