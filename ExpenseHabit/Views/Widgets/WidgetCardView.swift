import SwiftUI
import SwiftData

/// Widget 卡片容器 — 根据 WidgetConfig 渲染对应的 Widget
struct WidgetCardView: View {
    let config: WidgetConfig
    let isEditing: Bool
    let onRemove: () -> Void
    let onAddHobby: () -> Void
    
    var body: some View {
        ZStack(alignment: .topLeading) {
            // Widget content
            widgetContent
                .padding(Design.Spacing.md)
                .frame(maxWidth: .infinity, minHeight: minHeight, maxHeight: maxHeight)
                .background(Design.Colors.card)
                .clipShape(RoundedRectangle(cornerRadius: Design.Radius.md))
                .overlay(
                    RoundedRectangle(cornerRadius: Design.Radius.md)
                        .stroke(Design.Colors.cardBorder, lineWidth: 1)
                )
            
            // Remove button in edit mode
            if isEditing {
                Button(action: onRemove) {
                    ZStack {
                        Circle()
                            .fill(Color.red)
                            .frame(width: 22, height: 22)
                        Image(systemName: "minus")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(.white)
                    }
                }
                .offset(x: -6, y: -6)
            }
        }
    }
    
    // MARK: - Content Router
    
    @ViewBuilder
    private var widgetContent: some View {
        switch config.widgetType {
        case .budgetStatus:
            BudgetWidget(size: config.size)
        case .hobbyCPH:
            HobbyCPHWidget(size: config.size, boundHobbyTitle: config.boundHobbyTitle)
        case .portfolioSummary:
            SummaryWidget(size: config.size)
        case .activeSession:
            ActiveSessionWidget(size: config.size)
        case .hobbyList:
            HobbyListWidget(size: config.size)
        case .quickAction:
            QuickActionWidget(size: config.size, onAddHobby: onAddHobby)
        case .topHobby:
            TopHobbyWidget(size: config.size)
        case .hobbyDetail:
            HobbyDetailWidget(size: config.size, boundHobbyTitle: config.boundHobbyTitle)
        }
    }
    
    // MARK: - Size
    
    private var minHeight: CGFloat {
        switch config.size {
        case .small: return 120
        case .medium: return 100
        case .large: return 240
        }
    }
    
    private var maxHeight: CGFloat {
        switch config.size {
        case .small: return 140
        case .medium: return 120
        case .large: return 300
        }
    }
}
