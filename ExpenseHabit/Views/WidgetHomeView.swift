import SwiftUI
import SwiftData
import UniformTypeIdentifiers

/// iOS 风格可自定义 Widget 首页
struct WidgetHomeView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \WidgetConfig.position) private var widgets: [WidgetConfig]
    @Query(sort: \Hobby.createdAt, order: .reverse) private var hobbies: [Hobby]
    
    @State private var isEditing = false
    @State private var showingAddSheet = false
    @State private var showingWidgetGallery = false
    @State private var showingAddSkill = false
    @State private var draggedWidget: WidgetConfig?
    
    private let columns = [
        GridItem(.flexible(), spacing: Design.Spacing.sm),
        GridItem(.flexible(), spacing: Design.Spacing.sm)
    ]
    
    var body: some View {
        ZStack {
            Design.Colors.background
                .ignoresSafeArea()
            
            if widgets.isEmpty {
                emptyState
            } else {
                ScrollView {
                    VStack(spacing: Design.Spacing.sm) {
                        widgetGrid
                        
                        // Add widget button in edit mode
                        if isEditing {
                            addWidgetButton
                                .padding(.top, Design.Spacing.sm)
                        }
                    }
                    .padding(.horizontal, Design.Spacing.md)
                    .padding(.vertical, Design.Spacing.sm)
                }
                .onDrop(of: [UTType.text], isTargeted: nil) { _ in
                    persistWidgetOrder()
                    return true
                }
            }
        }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                HStack(spacing: Design.Spacing.sm) {
                    if isEditing {
                        Button("完成") {
                            HapticManager.buttonTapped()
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                                isEditing = false
                            }
                        }
                        .font(Design.Fonts.cardTitle(size: 15))
                        .foregroundStyle(Design.Colors.accent)
                        .appleButtonStyle()
                    } else {
                        // Customize button
                        Button(action: {
                            HapticManager.buttonTapped()
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                                isEditing = true
                            }
                        }) {
                            Image(systemName: "square.grid.2x2")
                                .font(.system(size: 18))
                                .foregroundStyle(Design.Colors.accent)
                        }
                        .appleButtonStyle()
                        

                    }
                }
            }
        }
        .sheet(isPresented: $showingWidgetGallery) {
            WidgetEditorView()
        }
        .sheet(isPresented: $showingAddSkill) {
            AddSkillView()
        }
        .onAppear {
            ensureDefaultWidgets()
        }
    }
    
    // MARK: - Widget Grid
    
    private var widgetGrid: some View {
        // We need to lay out items manually to handle column spans
        // Small = 1 col, Medium/Large = 2 cols
        let layout = buildLayout()
        
        return LazyVStack(spacing: Design.Spacing.sm) {
            ForEach(layout, id: \.id) { row in
                switch row {
                case .full(let config):
                    draggableWidgetCard(for: config)
                case .pair(let left, let right):
                    HStack(spacing: Design.Spacing.sm) {
                        draggableWidgetCard(for: left)
                        draggableWidgetCard(for: right)
                    }
                case .singleSmall(let config):
                    HStack(spacing: Design.Spacing.sm) {
                        draggableWidgetCard(for: config)
                        Spacer()
                            .frame(maxWidth: .infinity)
                    }
                }
            }
        }
    }
    
    // MARK: - Layout Builder
    
    private enum LayoutRow: Identifiable {
        case full(WidgetConfig)           // medium or large (spans 2 cols)
        case pair(WidgetConfig, WidgetConfig)  // two small side by side
        case singleSmall(WidgetConfig)    // lone small widget
        
        var id: String {
            switch self {
            case .full(let c): return c.persistentModelID.hashValue.description
            case .pair(let l, let r): return "\(l.persistentModelID.hashValue)-\(r.persistentModelID.hashValue)"
            case .singleSmall(let c): return "s-\(c.persistentModelID.hashValue)"
            }
        }
    }
    
    private func buildLayout() -> [LayoutRow] {
        var rows: [LayoutRow] = []
        var smallBuffer: WidgetConfig? = nil
        
        let sorted = widgets.filter(\.isVisible).sorted(by: { $0.position < $1.position })
        
        for config in sorted {
            if config.size == .small {
                if let buffered = smallBuffer {
                    // Pair two smalls together
                    rows.append(.pair(buffered, config))
                    smallBuffer = nil
                } else {
                    smallBuffer = config
                }
            } else {
                // Flush any buffered small first
                if let buffered = smallBuffer {
                    rows.append(.singleSmall(buffered))
                    smallBuffer = nil
                }
                rows.append(.full(config))
            }
        }
        
        // Flush remaining small
        if let buffered = smallBuffer {
            rows.append(.singleSmall(buffered))
        }
        
        return rows
    }
    
    // MARK: - Widget Card
    
    private func widgetCard(for config: WidgetConfig) -> some View {
        WidgetCardView(
            config: config,
            isEditing: isEditing,
            onRemove: { removeWidget(config) },
            onAddSkill: { showingAddSkill = true }
        )
        .onTapGesture {
            if !isEditing {
                handleWidgetTap(config)
            }
        }
        .onLongPressGesture(minimumDuration: 0.5) {
            guard !isEditing else { return }
            HapticManager.sessionStart()
            withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                isEditing = true
            }
        }
    }

    @ViewBuilder
    private func draggableWidgetCard(for config: WidgetConfig) -> some View {
        let card = widgetCard(for: config)
            .wiggle(isEditing)
            .opacity(draggedWidget?.persistentModelID == config.persistentModelID ? 0.7 : 1.0)
        
        if isEditing {
            card
                .onDrag {
                    draggedWidget = config
                    return NSItemProvider(object: NSString(string: "\(config.position)"))
                }
                .onDrop(of: [UTType.text], delegate: WidgetDropDelegate(
                    target: config,
                    draggedWidget: $draggedWidget,
                    onMove: moveDraggedWidget,
                    onDropFinished: persistWidgetOrder
                ))
        } else {
            card
        }
    }
    
    // MARK: - Add Widget Button
    
    private var addWidgetButton: some View {
        Button(action: { showingWidgetGallery = true }) {
            HStack(spacing: Design.Spacing.sm) {
                Image(systemName: "plus.circle.fill")
                    .font(.system(size: 20))
                Text("添加组件")
                    .font(Design.Fonts.cardTitle(size: 15))
            }
            .foregroundStyle(Design.Colors.accent)
            .frame(maxWidth: .infinity)
            .padding(.vertical, Design.Spacing.md)
            .background(Design.Colors.accent.opacity(0.08))
            .clipShape(RoundedRectangle(cornerRadius: Design.Radius.md))
            .overlay(
                RoundedRectangle(cornerRadius: Design.Radius.md)
                    .stroke(Design.Colors.accent.opacity(0.2), style: StrokeStyle(lineWidth: 2, dash: [8, 4]))
            )
        }
        .buttonStyle(AppleButtonStyle())
    }
    
    // MARK: - Empty State
    
    private var emptyState: some View {
        VStack(spacing: Design.Spacing.lg) {
            Image("Logo")
                .resizable()
                .scaledToFit()
                .frame(width: 80, height: 80)
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .opacity(0.8)
            
            VStack(spacing: Design.Spacing.sm) {
                Text("自定义你的首页")
                    .font(Design.Fonts.cardTitle(size: 20))
                    .foregroundStyle(Design.Colors.textPrimary)
                
                Text("添加组件来构建你的个性化看板")
                    .font(Design.Fonts.body())
                    .foregroundStyle(Design.Colors.textSecondary)
                    .multilineTextAlignment(.center)
            }
            
            Button(action: { showingWidgetGallery = true }) {
                HStack(spacing: 8) {
                    Image(systemName: "plus")
                    Text("添加组件")
                }
                .font(Design.Fonts.cardTitle(size: 15))
                .foregroundStyle(Design.Colors.card)
                .padding(.horizontal, Design.Spacing.lg)
                .padding(.vertical, Design.Spacing.md)
                .background(Design.Colors.accent)
                .clipShape(RoundedRectangle(cornerRadius: Design.Radius.md))
            }
            .appleButtonStyle()
        }
    }
    
    // MARK: - Actions
    
    private func removeWidget(_ config: WidgetConfig) {
        HapticManager.buttonTapped()
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            modelContext.delete(config)
        }
    }

    private func moveDraggedWidget(_ dragged: WidgetConfig, to target: WidgetConfig) {
        guard dragged.persistentModelID != target.persistentModelID else { return }
        
        var orderedVisible = widgets
            .filter(\.isVisible)
            .sorted(by: { $0.position < $1.position })
        
        guard
            let from = orderedVisible.firstIndex(where: { $0.persistentModelID == dragged.persistentModelID }),
            let to = orderedVisible.firstIndex(where: { $0.persistentModelID == target.persistentModelID }),
            from != to
        else {
            return
        }
        
        HapticManager.selectionChanged()
        withAnimation(.spring(response: 0.3, dampingFraction: 0.75)) {
            let moving = orderedVisible.remove(at: from)
            orderedVisible.insert(moving, at: to)
            applyWidgetOrder(orderedVisible)
        }
    }

    private func applyWidgetOrder(_ visibleOrder: [WidgetConfig]) {
        for (index, widget) in visibleOrder.enumerated() {
            widget.position = index
        }
        
        let hiddenWidgets = widgets
            .filter { !$0.isVisible }
            .sorted(by: { $0.position < $1.position })
        
        for (offset, widget) in hiddenWidgets.enumerated() {
            widget.position = visibleOrder.count + offset
        }
    }

    private func persistWidgetOrder() {
        guard draggedWidget != nil else { return }
        draggedWidget = nil
        try? modelContext.save()
    }
    
    private func handleWidgetTap(_ config: WidgetConfig) {
        // Widget taps handled by NavigationLink in parent or specific actions
        // For now, skill list and skill CPH widgets could navigate
    }
    
    private func ensureDefaultWidgets() {
        guard widgets.isEmpty else { return }
        let defaults = WidgetConfig.defaultWidgets()
        for widget in defaults {
            modelContext.insert(widget)
        }
    }
}

private struct WidgetDropDelegate: DropDelegate {
    let target: WidgetConfig
    @Binding var draggedWidget: WidgetConfig?
    let onMove: (WidgetConfig, WidgetConfig) -> Void
    let onDropFinished: () -> Void
    
    func dropEntered(info: DropInfo) {
        guard let draggedWidget else { return }
        onMove(draggedWidget, target)
    }
    
    func dropUpdated(info: DropInfo) -> DropProposal? {
        DropProposal(operation: .move)
    }
    
    func performDrop(info: DropInfo) -> Bool {
        onDropFinished()
        return true
    }
}

// MARK: - Wiggle Modifier (iOS-style jiggle)

struct WiggleModifier: ViewModifier {
    let isWiggling: Bool
    
    @State private var animating = false
    
    // Randomize per-instance for organic feel
    private let amplitude: Double = Double.random(in: 0.6...1.0)
    private let duration: Double = Double.random(in: 0.10...0.16)
    
    func body(content: Content) -> some View {
        content
            .rotationEffect(.degrees(isWiggling ? (animating ? amplitude : -amplitude) : 0))
            .offset(y: isWiggling ? (animating ? 0.5 : -0.5) : 0)
            .animation(
                isWiggling
                    ? .easeInOut(duration: duration).repeatForever(autoreverses: true)
                    : .spring(response: 0.3, dampingFraction: 0.7),
                value: animating
            )
            .animation(
                .spring(response: 0.3, dampingFraction: 0.7),
                value: isWiggling
            )
            .onChange(of: isWiggling) { _, newValue in
                if newValue {
                    animating = true
                } else {
                    animating = false
                }
            }
            .onAppear {
                if isWiggling {
                    animating = true
                }
            }
    }
}

extension View {
    func wiggle(_ isWiggling: Bool) -> some View {
        modifier(WiggleModifier(isWiggling: isWiggling))
    }
}
