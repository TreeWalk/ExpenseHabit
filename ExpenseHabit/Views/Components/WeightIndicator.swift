import SwiftUI

/// 10-dot weight indicator showing the ValueIndex (爽感评分)
struct WeightIndicator: View {
    let valueIndex: Int // 1...10
    let dotSize: CGFloat
    
    init(valueIndex: Int, dotSize: CGFloat = 8) {
        self.valueIndex = min(max(valueIndex, 0), 10)
        self.dotSize = dotSize
    }
    
    var body: some View {
        HStack(spacing: dotSize * 0.6) {
            ForEach(1...10, id: \.self) { index in
                Circle()
                    .fill(index <= valueIndex ? Design.Colors.accent : Design.Colors.dotInactive)
                    .frame(width: dotSize, height: dotSize)
                    .opacity(index <= valueIndex ? 1.0 : 0.5)
            }
        }
    }
}

#Preview {
    VStack(spacing: 20) {
        WeightIndicator(valueIndex: 10)
        WeightIndicator(valueIndex: 7)
        WeightIndicator(valueIndex: 2)
    }
    .padding()
    .background(Design.Colors.background)
}
