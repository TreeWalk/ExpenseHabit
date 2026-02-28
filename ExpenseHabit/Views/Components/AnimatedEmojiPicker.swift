import SwiftUI

// MARK: - Emoji Data Model

struct EmojiItem: Identifiable {
    let emoji: String
    let label: String
    /// Lottie JSON filename in bundle (nil = static system emoji only)
    let animationName: String?
    
    var id: String {
        "\(emoji)|\(animationName ?? "static")"
    }

    var isAnimated: Bool {
        animationName != nil
    }
}

// MARK: - Emoji Catalog

enum EmojiCatalog {
    // Animated Noto emojis — one entry per bundled Lottie JSON
    static let animated: [EmojiItem] = [
        EmojiItem(emoji: "🎯", label: "目标",  animationName: "emoji_1f3af"),
        EmojiItem(emoji: "🔥", label: "热情",  animationName: "emoji_1f525"),
        EmojiItem(emoji: "🌱", label: "成长",  animationName: "emoji_1f331"),
        EmojiItem(emoji: "⚡️",label: "能量",  animationName: "emoji_26a1"),
        EmojiItem(emoji: "✨", label: "闪耀",  animationName: "emoji_2728"),
        EmojiItem(emoji: "🌊", label: "冲浪",  animationName: "emoji_1f30a"),
        EmojiItem(emoji: "🎾", label: "网球",  animationName: "emoji_1f3be"),
        EmojiItem(emoji: "🏕", label: "露营",  animationName: "emoji_1f3d5"),
    ]
    
    static let availableAnimated: [EmojiItem] = animated.filter { item in
        guard let name = item.animationName else { return false }
        return AnimatedEmojiView.hasBundledAnimation(named: name)
    }

    // Common static emojis grouped by category (no Lottie files needed)
    static let staticCategories: [(title: String, items: [EmojiItem])] = [
        ("运动", [
            EmojiItem(emoji: "⚽", label: "足球",    animationName: nil),
            EmojiItem(emoji: "⚾", label: "棒球",    animationName: nil),
            EmojiItem(emoji: "🥎", label: "垒球",    animationName: nil),
            EmojiItem(emoji: "🏀", label: "篮球",    animationName: nil),
            EmojiItem(emoji: "🏸", label: "羽毛球",  animationName: nil),
            EmojiItem(emoji: "🥍", label: "长曲棍球", animationName: nil),
            EmojiItem(emoji: "🏏", label: "板球",    animationName: nil),
            EmojiItem(emoji: "🏑", label: "曲棍球",  animationName: nil),
            EmojiItem(emoji: "🏒", label: "冰球",    animationName: nil),
            EmojiItem(emoji: "⛸️", label: "滑冰",    animationName: nil),
            EmojiItem(emoji: "🛼", label: "轮滑",    animationName: nil),
            EmojiItem(emoji: "🩰", label: "芭蕾舞鞋", animationName: nil),
            EmojiItem(emoji: "🏓", label: "乒乓球",  animationName: nil),
            EmojiItem(emoji: "🥊", label: "拳击",    animationName: nil),
            EmojiItem(emoji: "🏹", label: "射箭",    animationName: nil),
            EmojiItem(emoji: "🤿", label: "潜水",    animationName: nil),
            EmojiItem(emoji: "🛹", label: "滑板",    animationName: nil),
            EmojiItem(emoji: "⛳", label: "高尔夫",  animationName: nil),
            EmojiItem(emoji: "🥏", label: "飞盘",    animationName: nil),
            EmojiItem(emoji: "🪃", label: "回旋镖",  animationName: nil),
            EmojiItem(emoji: "🪁", label: "风筝",    animationName: nil),
            EmojiItem(emoji: "🎣", label: "钓鱼",    animationName: nil),
            EmojiItem(emoji: "🥋", label: "武道服",  animationName: nil),
            EmojiItem(emoji: "🎱", label: "台球",    animationName: nil),
            EmojiItem(emoji: "🏌️", label: "高尔夫", animationName: nil),
        ]),
        ("艺术", [
            EmojiItem(emoji: "🎻", label: "小提琴",  animationName: nil),
            EmojiItem(emoji: "🎷", label: "萨克斯",  animationName: nil),
            EmojiItem(emoji: "🎺", label: "小号",    animationName: nil),
            EmojiItem(emoji: "🪉", label: "竖琴",    animationName: nil),
            EmojiItem(emoji: "🥁", label: "鼓",      animationName: nil),
            EmojiItem(emoji: "🪇", label: "沙锤",    animationName: nil),
            EmojiItem(emoji: "🖌️", label: "画笔",   animationName: nil),
            EmojiItem(emoji: "✏️", label: "写作",   animationName: nil),
            EmojiItem(emoji: "🎭", label: "戏剧",    animationName: nil),
            EmojiItem(emoji: "🎬", label: "电影",    animationName: nil),
            EmojiItem(emoji: "🎤", label: "唱歌",    animationName: nil),
            EmojiItem(emoji: "🧶", label: "编织",    animationName: nil),
        ]),
        ("生活", [
            EmojiItem(emoji: "🍳", label: "烹饪",    animationName: nil),
            EmojiItem(emoji: "☕", label: "咖啡",    animationName: nil),
            EmojiItem(emoji: "🧁", label: "烘焙",    animationName: nil),
            EmojiItem(emoji: "🐶", label: "养宠",    animationName: nil),
            EmojiItem(emoji: "🌍", label: "旅行",    animationName: nil),
            EmojiItem(emoji: "🧘", label: "冥想",    animationName: nil),
            EmojiItem(emoji: "♟", label: "棋类",    animationName: nil),
            EmojiItem(emoji: "🔭", label: "天文",    animationName: nil),
            EmojiItem(emoji: "🎳", label: "保龄球",  animationName: nil),
            EmojiItem(emoji: "🎲", label: "骰子",    animationName: nil),
            EmojiItem(emoji: "🎰", label: "老虎机",  animationName: nil),
            EmojiItem(emoji: "🪄", label: "魔法棒",  animationName: nil),
            EmojiItem(emoji: "📸", label: "相机闪光", animationName: nil),
            EmojiItem(emoji: "🫟", label: "飞溅",    animationName: nil),
        ]),
    ]
}

// MARK: - Emoji Picker View

struct AnimatedEmojiPicker: View {
    @Binding var selectedEmoji: String
    @Environment(\.dismiss) private var dismiss

    @State private var activeTab: PickerTab = .animated
    @State private var customEmoji: String = ""
    @FocusState private var isInputFocused: Bool

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 8), count: 5)

    enum PickerTab: String, CaseIterable {
        case animated = "动态 ⚡"
        case all      = "全部"
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Preview bar
                previewBar

                // Tab selector
                Picker("", selection: $activeTab) {
                    ForEach(PickerTab.allCases, id: \.self) {
                        Text($0.rawValue).tag($0)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, Design.Spacing.md)
                .padding(.top, Design.Spacing.sm)

                // Content
                ScrollView {
                    if activeTab == .animated {
                        animatedGrid
                    } else {
                        allEmojiContent
                    }
                }
            }
            .background(Design.Colors.background.ignoresSafeArea())
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                        .foregroundStyle(Design.Colors.textSecondary)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("确定") {
                        dismiss()
                    }
                    .fontWeight(.semibold)
                    .foregroundStyle(Design.Colors.accent)
                }
            }
        }
    }

    // MARK: - Preview Bar

    private var previewBar: some View {
        HStack(spacing: Design.Spacing.md) {
            AnimatedEmojiView(emoji: selectedEmoji.isEmpty ? "🎯" : selectedEmoji, size: 56)
                .frame(width: 64, height: 64)
                .background(Design.Colors.card)
                .clipShape(RoundedRectangle(cornerRadius: Design.Radius.md))
                .overlay(
                    RoundedRectangle(cornerRadius: Design.Radius.md)
                        .stroke(Design.Colors.accent.opacity(0.4), lineWidth: 1.5)
                )

            VStack(alignment: .leading, spacing: 2) {
                Text(selectedEmoji.isEmpty ? "未选择" : "已选择")
                    .font(Design.Fonts.label(size: 11))
                    .foregroundStyle(Design.Colors.textTertiary)
                Text(selectedEmoji.isEmpty ? "请从下方选择" : selectedEmoji)
                    .font(Design.Fonts.cardTitle(size: 17))
                    .foregroundStyle(Design.Colors.textPrimary)
            }

            Spacer()
        }
        .padding(Design.Spacing.md)
        .background(Design.Colors.card)
    }

    // MARK: - Animated Grid

    private var animatedGrid: some View {
        return LazyVGrid(columns: columns, spacing: 10) {
            ForEach(EmojiCatalog.availableAnimated) { item in
                emojiCell(item)
            }
        }
        .padding(Design.Spacing.md)
    }

    // MARK: - All Emoji Content

    private var allEmojiContent: some View {
        VStack(alignment: .leading, spacing: Design.Spacing.lg) {
            // Animated section in "All" tab
            if !EmojiCatalog.availableAnimated.isEmpty {
                categorySection(title: "动态 ⚡", items: EmojiCatalog.availableAnimated)
            }

            // Static categories
            ForEach(EmojiCatalog.staticCategories, id: \.title) { category in
                categorySection(title: category.title, items: category.items)
            }

            // Custom input row
            customInputSection
        }
        .padding(Design.Spacing.md)
    }

    private func categorySection(title: String, items: [EmojiItem]) -> some View {
        VStack(alignment: .leading, spacing: Design.Spacing.sm) {
            Text(title)
                .font(Design.Fonts.label(size: 12))
                .foregroundStyle(Design.Colors.textTertiary)
                .padding(.horizontal, 2)

            LazyVGrid(columns: columns, spacing: 8) {
                ForEach(items) { item in
                    emojiCell(item)
                }
            }
        }
    }

    private var customInputSection: some View {
        VStack(alignment: .leading, spacing: Design.Spacing.sm) {
            Text("输入其他表情")
                .font(Design.Fonts.label(size: 12))
                .foregroundStyle(Design.Colors.textTertiary)
                .padding(.horizontal, 2)

            HStack(spacing: Design.Spacing.sm) {
                TextField("点击输入任意 emoji…", text: $customEmoji)
                    .font(.system(size: 28))
                    .multilineTextAlignment(.center)
                    .focused($isInputFocused)
                    .frame(height: 56)
                    .frame(maxWidth: .infinity)
                    .background(Design.Colors.card)
                    .clipShape(RoundedRectangle(cornerRadius: Design.Radius.md))
                    .overlay(RoundedRectangle(cornerRadius: Design.Radius.md)
                        .stroke(isInputFocused ? Design.Colors.accent.opacity(0.5) : Design.Colors.cardBorder, lineWidth: 1))
                    .onChange(of: customEmoji) { _, newValue in
                        // Keep only the last emoji character entered
                        let emojis = newValue.filter { $0.unicodeScalars.allSatisfy { $0.properties.isEmoji } }
                        if !emojis.isEmpty {
                            let last = String(emojis.suffix(1))
                            selectedEmoji = last
                            customEmoji = last
                        }
                    }

                if !customEmoji.isEmpty {
                    Button(action: {
                        customEmoji = ""
                        selectedEmoji = ""
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(Design.Colors.textTertiary)
                            .font(.system(size: 20))
                    }
                }
            }
        }
        .padding(.bottom, Design.Spacing.xl)
    }

    // MARK: - Emoji Cell

    private func emojiCell(_ item: EmojiItem) -> some View {
        let isSelected = emojiSelectionKey(selectedEmoji) == emojiSelectionKey(item.emoji)

        return Button(action: {
            HapticManager.selectionChanged()
            selectedEmoji = item.emoji
            customEmoji = ""
        }) {
            ZStack(alignment: .topTrailing) {
                VStack(spacing: 4) {
                    AnimatedEmojiView(emoji: item.emoji, size: 40, isAnimating: isSelected)
                        .frame(width: 48, height: 48)

                    Text(item.label)
                        .font(.system(size: 9, weight: .medium, design: .rounded))
                        .foregroundStyle(isSelected ? Design.Colors.accent : Design.Colors.textTertiary)
                        .lineLimit(1)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: Design.Radius.sm)
                        .fill(isSelected ? Design.Colors.accent.opacity(0.1) : Design.Colors.card)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: Design.Radius.sm)
                        .stroke(isSelected ? Design.Colors.accent.opacity(0.6) : Design.Colors.cardBorder.opacity(0.4), lineWidth: isSelected ? 1.5 : 0.5)
                )

                // ⚡ badge for animated emojis
                if item.isAnimated {
                    Text("⚡")
                        .font(.system(size: 8))
                        .padding(2)
                        .background(Color.yellow.opacity(0.85))
                        .clipShape(Circle())
                        .offset(x: 2, y: -2)
                }
            }
        }
        .buttonStyle(.plain)
        .appleButtonStyle()
    }
    
    /// Normalize emoji variants (e.g. ⚡ vs ⚡️) for selection matching.
    private func emojiSelectionKey(_ value: String) -> String {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        let withoutVS16 = trimmed.replacingOccurrences(of: "\u{FE0F}", with: "")
        return withoutVS16.replacingOccurrences(of: "\u{FE0E}", with: "")
    }
}

#Preview {
    @Previewable @State var emoji = "🎯"
    AnimatedEmojiPicker(selectedEmoji: $emoji)
}
