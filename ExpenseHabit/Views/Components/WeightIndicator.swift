import SwiftUI

/// 10级爽感评分的线性进度条
struct WeightIndicator: View {
    let valueIndex: Int // 1...10
    let height: CGFloat
    
    init(valueIndex: Int, dotSize: CGFloat = 8) {
        self.valueIndex = min(max(valueIndex, 0), 10)
        self.height = dotSize
    }
    
    var body: some View {
        let barWidth: CGFloat = height * 15.0 // Maintain similar width to the old dot version
        ZStack(alignment: .leading) {
            RoundedRectangle(cornerRadius: height / 2)
                .fill(Design.Colors.dotInactive.opacity(0.5))
                .frame(width: barWidth, height: height)
            
            RoundedRectangle(cornerRadius: height / 2)
                .fill(Design.Colors.accent)
                .frame(width: barWidth * CGFloat(valueIndex) / 10.0, height: height)
        }
        // Ensuring it behaves nicely in layout mimicking old intrinsic frame
        .frame(width: barWidth, height: height)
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
