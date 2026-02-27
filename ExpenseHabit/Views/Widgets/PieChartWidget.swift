import SwiftUI
import SwiftData

/// 费用分布饼状图 Widget — 各技能费用占比
struct PieChartWidget: View {
    let size: WidgetSize
    @Query(sort: \Hobby.createdAt, order: .reverse) private var hobbies: [Hobby]
    
    private var totalCost: Double {
        hobbies.reduce(0) { $0 + $1.totalCost }
    }
    
    /// Sorted by cost descending, filtering out zero-cost hobbies
    private var slices: [(hobby: Hobby, ratio: Double)] {
        guard totalCost > 0 else { return [] }
        return hobbies
            .filter { $0.totalCost > 0 }
            .sorted { $0.totalCost > $1.totalCost }
            .map { (hobby: $0, ratio: $0.totalCost / totalCost) }
    }
    
    var body: some View {
        switch size {
        case .small:
            smallView
        case .medium:
            mediumView
        case .large:
            largeView
        }
    }
    
    // MARK: - Small
    
    private var smallView: some View {
        VStack(spacing: Design.Spacing.sm) {
            if slices.isEmpty {
                emptyState
            } else {
                PieRing(slices: slices.map { $0.ratio }, lineWidth: 8)
                    .frame(width: 52, height: 52)
                    .overlay(
                        Text("¥\(String(format: "%.0f", totalCost))")
                            .font(Design.Fonts.delta(size: 10))
                            .foregroundStyle(Design.Colors.textPrimary)
                            .monospacedDigit()
                            .lineLimit(1)
                            .minimumScaleFactor(0.5)
                    )
                Text("费用分布")
                    .font(Design.Fonts.label(size: 10))
                    .foregroundStyle(Design.Colors.textTertiary)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    // MARK: - Medium
    
    private var mediumView: some View {
        HStack(spacing: Design.Spacing.md) {
            if slices.isEmpty {
                emptyState
                    .frame(maxWidth: .infinity)
            } else {
                PieRing(slices: slices.map { $0.ratio }, lineWidth: 10)
                    .frame(width: 64, height: 64)
                    .overlay(
                        VStack(spacing: 0) {
                            Text("¥\(String(format: "%.0f", totalCost))")
                                .font(Design.Fonts.delta(size: 11))
                                .foregroundStyle(Design.Colors.textPrimary)
                                .monospacedDigit()
                        }
                    )
                
                VStack(alignment: .leading, spacing: Design.Spacing.xs) {
                    ForEach(Array(slices.prefix(3).enumerated()), id: \.offset) { index, slice in
                        legendRow(
                            color: Design.Colors.morandiPalette[index % Design.Colors.morandiPalette.count],
                            name: slice.hobby.title,
                            percent: slice.ratio
                        )
                    }
                    if slices.count > 3 {
                        Text("⋯ 还有 \(slices.count - 3) 项")
                            .font(Design.Fonts.label(size: 9))
                            .foregroundStyle(Design.Colors.textTertiary)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    // MARK: - Large
    
    private var largeView: some View {
        VStack(spacing: Design.Spacing.md) {
            if slices.isEmpty {
                emptyState
            } else {
                HStack(spacing: Design.Spacing.lg) {
                    PieRing(slices: slices.map { $0.ratio }, lineWidth: 14)
                        .frame(width: 96, height: 96)
                        .overlay(
                            VStack(spacing: 0) {
                                Text("¥\(String(format: "%.0f", totalCost))")
                                    .font(Design.Fonts.delta(size: 14))
                                    .foregroundStyle(Design.Colors.textPrimary)
                                    .monospacedDigit()
                                Text("总费用")
                                    .font(Design.Fonts.label(size: 9))
                                    .foregroundStyle(Design.Colors.textTertiary)
                            }
                        )
                    
                    VStack(alignment: .leading, spacing: Design.Spacing.xs) {
                        ForEach(Array(slices.prefix(5).enumerated()), id: \.offset) { index, slice in
                            legendRow(
                                color: Design.Colors.morandiPalette[index % Design.Colors.morandiPalette.count],
                                name: slice.hobby.title,
                                percent: slice.ratio,
                                showAmount: true,
                                amount: slice.hobby.totalCost
                            )
                        }
                        if slices.count > 5 {
                            Text("⋯ 还有 \(slices.count - 5) 项")
                                .font(Design.Fonts.label(size: 9))
                                .foregroundStyle(Design.Colors.textTertiary)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    // MARK: - Components
    
    private var emptyState: some View {
        VStack(spacing: Design.Spacing.sm) {
            Text("🥧")
                .font(.system(size: 20))
            Text("暂无费用数据")
                .font(Design.Fonts.label(size: 11))
                .foregroundStyle(Design.Colors.textTertiary)
        }
    }
    
    private func legendRow(
        color: Color,
        name: String,
        percent: Double,
        showAmount: Bool = false,
        amount: Double = 0
    ) -> some View {
        HStack(spacing: Design.Spacing.xs) {
            RoundedRectangle(cornerRadius: 2)
                .fill(color)
                .frame(width: 8, height: 8)
            Text(name)
                .font(Design.Fonts.body(size: 11))
                .foregroundStyle(Design.Colors.textPrimary)
                .lineLimit(1)
            Spacer()
            if showAmount {
                Text("¥\(String(format: "%.0f", amount))")
                    .font(Design.Fonts.label(size: 10))
                    .foregroundStyle(Design.Colors.textSecondary)
                    .monospacedDigit()
            }
            Text("\(Int(percent * 100))%")
                .font(Design.Fonts.label(size: 10))
                .foregroundStyle(Design.Colors.textTertiary)
                .monospacedDigit()
        }
    }
}

// MARK: - Pie Ring Shape

private struct PieRing: View {
    let slices: [Double]
    let lineWidth: CGFloat
    
    var body: some View {
        Canvas { context, size in
            let center = CGPoint(x: size.width / 2, y: size.height / 2)
            let radius = min(size.width, size.height) / 2 - lineWidth / 2
            var startAngle = Angle.degrees(-90)
            let colors = Design.Colors.morandiPalette
            
            for (index, ratio) in slices.enumerated() {
                let sweep = Angle.degrees(ratio * 360)
                let endAngle = startAngle + sweep
                
                var path = Path()
                path.addArc(
                    center: center,
                    radius: radius,
                    startAngle: startAngle,
                    endAngle: endAngle,
                    clockwise: false
                )
                
                context.stroke(
                    path,
                    with: .color(colors[index % colors.count]),
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                )
                
                startAngle = endAngle
            }
        }
    }
}
