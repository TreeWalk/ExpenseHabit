import SwiftUI
import SwiftData

/// Widget 画廊 — 添加新 Widget 的选择界面
struct WidgetEditorView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \WidgetConfig.position) private var existingWidgets: [WidgetConfig]
    
    @State private var selectedType: WidgetType?
    @State private var selectedSize: WidgetSize = .medium
    
    var body: some View {
        NavigationStack {
            ZStack {
                Design.Colors.background
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: Design.Spacing.lg) {
                        // Header
                        VStack(spacing: Design.Spacing.sm) {
                            Text("选择要添加的组件")
                                .font(Design.Fonts.cardTitle(size: 18))
                                .foregroundStyle(Design.Colors.textPrimary)
                            Text("点击组件类型，选择尺寸后添加到首页")
                                .font(Design.Fonts.label(size: 13))
                                .foregroundStyle(Design.Colors.textTertiary)
                        }
                        .padding(.top, Design.Spacing.md)
                        
                        // Widget type list
                        ForEach(WidgetType.allCases, id: \.self) { type in
                            widgetTypeRow(type)
                        }
                    }
                    .padding(Design.Spacing.md)
                }
            }
            .navigationTitle("组件画廊")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("关闭") {
                        dismiss()
                    }
                    .foregroundStyle(Design.Colors.accent)
                }
            }
        }
    }
    
    // MARK: - Widget Type Row
    
    private func widgetTypeRow(_ type: WidgetType) -> some View {
        VStack(spacing: Design.Spacing.sm) {
            // Type header
            HStack(spacing: Design.Spacing.sm) {
                Text(type.icon)
                    .font(.system(size: 24))
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(type.displayName)
                        .font(Design.Fonts.cardTitle(size: 15))
                        .foregroundStyle(Design.Colors.textPrimary)
                    Text(type.description)
                        .font(Design.Fonts.label(size: 12))
                        .foregroundStyle(Design.Colors.textTertiary)
                }
                
                Spacer()
            }
            
            // Size options
            HStack(spacing: Design.Spacing.sm) {
                ForEach(type.supportedSizes, id: \.self) { size in
                    Button(action: { addWidget(type: type, size: size) }) {
                        VStack(spacing: 4) {
                            sizePreview(size)
                            Text(size.displayName)
                                .font(Design.Fonts.label(size: 11))
                                .foregroundStyle(Design.Colors.textSecondary)
                        }
                        .padding(Design.Spacing.sm)
                        .background(Design.Colors.background)
                        .clipShape(RoundedRectangle(cornerRadius: Design.Radius.sm))
                        .overlay(
                            RoundedRectangle(cornerRadius: Design.Radius.sm)
                                .stroke(Design.Colors.cardBorder, lineWidth: 1)
                        )
                    }
                    .buttonStyle(.plain)
                }
                
                Spacer()
            }
        }
        .padding(Design.Spacing.md)
        .background(Design.Colors.card)
        .clipShape(RoundedRectangle(cornerRadius: Design.Radius.md))
        .overlay(
            RoundedRectangle(cornerRadius: Design.Radius.md)
                .stroke(Design.Colors.cardBorder, lineWidth: 1)
        )
    }
    
    // MARK: - Size Preview
    
    private func sizePreview(_ size: WidgetSize) -> some View {
        Group {
            switch size {
            case .small:
                RoundedRectangle(cornerRadius: 4)
                    .fill(Design.Colors.accent.opacity(0.15))
                    .frame(width: 32, height: 32)
                    .overlay(
                        RoundedRectangle(cornerRadius: 4)
                            .stroke(Design.Colors.accent.opacity(0.3), lineWidth: 1)
                    )
            case .medium:
                RoundedRectangle(cornerRadius: 4)
                    .fill(Design.Colors.accent.opacity(0.15))
                    .frame(width: 64, height: 32)
                    .overlay(
                        RoundedRectangle(cornerRadius: 4)
                            .stroke(Design.Colors.accent.opacity(0.3), lineWidth: 1)
                    )
            case .large:
                RoundedRectangle(cornerRadius: 4)
                    .fill(Design.Colors.accent.opacity(0.15))
                    .frame(width: 64, height: 64)
                    .overlay(
                        RoundedRectangle(cornerRadius: 4)
                            .stroke(Design.Colors.accent.opacity(0.3), lineWidth: 1)
                    )
            }
        }
    }
    
    // MARK: - Actions
    
    private func addWidget(type: WidgetType, size: WidgetSize) {
        let nextPosition = (existingWidgets.map(\.position).max() ?? -1) + 1
        let newWidget = WidgetConfig(type: type, size: size, position: nextPosition)
        modelContext.insert(newWidget)
        dismiss()
    }
}
