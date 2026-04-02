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
    // Animated Noto emojis — grouped by category, matching staticCategories structure
    static let animatedCategories: [(title: String, items: [EmojiItem])] = [
        ("运动 ⚡", [
            EmojiItem(emoji: "⚽", label: "足球",    animationName: "emoji_26bd"),
            EmojiItem(emoji: "⚾", label: "棒球",    animationName: "emoji_26be"),
            EmojiItem(emoji: "🥎", label: "垒球",    animationName: "emoji_1f94e"),
            EmojiItem(emoji: "🏸", label: "羽毛球",  animationName: "emoji_1f3f8"),
            EmojiItem(emoji: "🥍", label: "长曲棍球", animationName: "emoji_1f94d"),
            EmojiItem(emoji: "🏏", label: "板球",    animationName: "emoji_1f3cf"),
            EmojiItem(emoji: "🏑", label: "曲棍球",  animationName: "emoji_1f3d1"),
            EmojiItem(emoji: "🏒", label: "冰球",    animationName: "emoji_1f3d2"),
            EmojiItem(emoji: "🛼", label: "轮滑",    animationName: "emoji_1f6fc"),
            EmojiItem(emoji: "⛳", label: "高尔夫",  animationName: "emoji_26f3"),
            EmojiItem(emoji: "🥏", label: "飞盘",    animationName: "emoji_1f94f"),
            EmojiItem(emoji: "🪃", label: "回旋镖",  animationName: "emoji_1fa83"),
            EmojiItem(emoji: "🪁", label: "风筝",    animationName: "emoji_1fa81"),
            EmojiItem(emoji: "🎣", label: "钓鱼",    animationName: "emoji_1f3a3"),
            EmojiItem(emoji: "🥋", label: "武道服",  animationName: "emoji_1f94b"),
            EmojiItem(emoji: "🎱", label: "台球",    animationName: "emoji_1f3b1"),
            EmojiItem(emoji: "🏓", label: "乒乓球",  animationName: "emoji_1f3d3"),
            EmojiItem(emoji: "🎾", label: "网球",    animationName: "emoji_1f3be"),
            EmojiItem(emoji: "🏕", label: "露营",    animationName: "emoji_1f3d5"),
            EmojiItem(emoji: "🌊", label: "冲浪",    animationName: "emoji_1f30a"),
        ]),
        ("艺术 ⚡", [
            EmojiItem(emoji: "🎷", label: "萨克斯",  animationName: "emoji_1f3b7"),
            EmojiItem(emoji: "🎺", label: "小号",    animationName: "emoji_1f3ba"),
            EmojiItem(emoji: "🎻", label: "小提琴",  animationName: "emoji_1f3bb"),
            EmojiItem(emoji: "🪉", label: "竖琴",    animationName: "emoji_1fa89"),
            EmojiItem(emoji: "🥁", label: "鼓",      animationName: "emoji_1f941"),
            EmojiItem(emoji: "🪇", label: "沙锤",    animationName: "emoji_1fa87"),
            EmojiItem(emoji: "🎬", label: "场记板",  animationName: "emoji_1f3ac"),
            EmojiItem(emoji: "📸", label: "相机闪光", animationName: "emoji_1f4f8"),
        ]),
        ("其他 ⚡", [
            EmojiItem(emoji: "🎯", label: "目标",    animationName: "emoji_1f3af"),
            EmojiItem(emoji: "🔥", label: "热情",    animationName: "emoji_1f525"),
            EmojiItem(emoji: "🌱", label: "成长",    animationName: "emoji_1f331"),
            EmojiItem(emoji: "⚡️", label: "能量",   animationName: "emoji_26a1"),
            EmojiItem(emoji: "✨", label: "闪耀",    animationName: "emoji_2728"),
            EmojiItem(emoji: "🎳", label: "保龄球",  animationName: "emoji_1f3b3"),
            EmojiItem(emoji: "🎰", label: "老虎机",  animationName: "emoji_1f3b0"),
            EmojiItem(emoji: "🪄", label: "魔法棒",  animationName: "emoji_1fa84"),
        ]),
    ]

    /// Flat list of all available animated items (those with a bundled file), for legacy use
    static let availableAnimated: [EmojiItem] = {
        animatedCategories.flatMap(\.items).filter { item in
            guard let name = item.animationName else { return false }
            return AnimatedEmojiView.hasBundledAnimation(named: name)
        }
    }()

    /// Per-category filtered lists — only includes items whose Lottie file actually exists in bundle
    static let availableAnimatedCategories: [(title: String, items: [EmojiItem])] = {
        animatedCategories.compactMap { category in
            let filtered = category.items.filter { item in
                guard let name = item.animationName else { return false }
                return AnimatedEmojiView.hasBundledAnimation(named: name)
            }
            return filtered.isEmpty ? nil : (title: category.title, items: filtered)
        }
    }()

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
            EmojiItem(emoji: "🛼", label: "轮滑",    animationName: nil),
            EmojiItem(emoji: "🏓", label: "乒乓球",  animationName: nil),
            EmojiItem(emoji: "🥊", label: "拳击",    animationName: nil),
            EmojiItem(emoji: "🏹", label: "射箭",    animationName: nil),
            EmojiItem(emoji: "🤿", label: "潜水",    animationName: nil),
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
            EmojiItem(emoji: "🎰", label: "老虎机",  animationName: nil),
            EmojiItem(emoji: "🪄", label: "魔法棒",  animationName: nil),
            EmojiItem(emoji: "📸", label: "相机闪光", animationName: nil),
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

    // Async loading state for available animated categories
    @State private var resolvedAnimatedCategories: [(title: String, items: [EmojiItem])] = []
    @State private var isLoadingAnimated: Bool = true

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 8), count: 5)
    private let categoryTitleMap = [
        "运动 ⚡": "Sports ⚡",
        "艺术 ⚡": "Arts ⚡",
        "其他 ⚡": "Other ⚡",
        "运动": "Sports",
        "艺术": "Arts",
        "生活": "Lifestyle"
    ]
    private let emojiLabelMap = [
        "足球": "Soccer",
        "棒球": "Baseball",
        "垒球": "Softball",
        "羽毛球": "Badminton",
        "长曲棍球": "Lacrosse",
        "板球": "Cricket",
        "曲棍球": "Field hockey",
        "冰球": "Hockey",
        "轮滑": "Skating",
        "高尔夫": "Golf",
        "飞盘": "Disc",
        "回旋镖": "Boomerang",
        "风筝": "Kite",
        "钓鱼": "Fishing",
        "武道服": "Martial arts",
        "台球": "Billiards",
        "乒乓球": "Table tennis",
        "网球": "Tennis",
        "露营": "Camping",
        "冲浪": "Surfing",
        "萨克斯": "Sax",
        "小号": "Trumpet",
        "小提琴": "Violin",
        "竖琴": "Harp",
        "鼓": "Drums",
        "沙锤": "Maracas",
        "场记板": "Clapperboard",
        "相机闪光": "Camera",
        "目标": "Goal",
        "热情": "Passion",
        "成长": "Growth",
        "能量": "Energy",
        "闪耀": "Sparkle",
        "保龄球": "Bowling",
        "老虎机": "Slots",
        "魔法棒": "Magic wand",
        "篮球": "Basketball",
        "拳击": "Boxing",
        "射箭": "Archery",
        "潜水": "Diving",
        "画笔": "Brush",
        "写作": "Writing",
        "戏剧": "Drama",
        "电影": "Film",
        "唱歌": "Singing",
        "编织": "Knitting",
        "烹饪": "Cooking",
        "咖啡": "Coffee",
        "烘焙": "Baking",
        "养宠": "Pets",
        "旅行": "Travel",
        "冥想": "Meditation",
        "棋类": "Board games",
        "天文": "Astronomy"
    ]

    enum PickerTab: String, CaseIterable {
        case animated = "动态 ⚡"
        case all      = "全部"

        var title: String {
            switch self {
            case .animated:
                return AppLocale.text(zhHans: "动态 ⚡", en: "Animated ⚡")
            case .all:
                return AppLocale.text(zhHans: "全部", en: "All")
            }
        }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Preview bar
                previewBar

                // Tab selector
                Picker("", selection: $activeTab) {
                    ForEach(PickerTab.allCases, id: \.self) {
                        Text($0.title).tag($0)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, Design.Spacing.md)
                .padding(.top, Design.Spacing.sm)

                // Content
                ScrollView {
                    if activeTab == .animated {
                        animatedContent
                    } else {
                        allEmojiContent
                    }
                }
            }
            .background(Design.Colors.background.ignoresSafeArea())
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(AppLocale.text(zhHans: "取消", en: "Cancel")) { dismiss() }
                        .foregroundStyle(Design.Colors.textSecondary)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(AppLocale.text(zhHans: "确定", en: "Done")) {
                        dismiss()
                    }
                    .fontWeight(.semibold)
                    .foregroundStyle(Design.Colors.accent)
                }
            }
        }
        .task {
            // Load available animated categories off main thread to avoid blocking UI
            let categories = await Task.detached(priority: .userInitiated) {
                EmojiCatalog.availableAnimatedCategories
            }.value
            await MainActor.run {
                resolvedAnimatedCategories = categories
                isLoadingAnimated = false
            }
        }
    }

    // MARK: - Preview Bar

    private var previewBar: some View {
        HStack(spacing: Design.Spacing.md) {
            // Static display only — no Lottie in the picker itself
            Text(selectedEmoji.isEmpty ? "🎯" : selectedEmoji)
                .font(.system(size: 38))
                .frame(width: 64, height: 64)
                .background(Design.Colors.card)
                .clipShape(RoundedRectangle(cornerRadius: Design.Radius.md))
                .overlay(
                    RoundedRectangle(cornerRadius: Design.Radius.md)
                        .stroke(Design.Colors.accent.opacity(0.4), lineWidth: 1.5)
                )
                .id(selectedEmoji)

            VStack(alignment: .leading, spacing: 4) {
                Text(selectedEmoji.isEmpty ? AppLocale.text(zhHans: "未选择", en: "Not selected") : AppLocale.text(zhHans: "已选择", en: "Selected"))
                    .font(Design.Fonts.label(size: 11))
                    .foregroundStyle(Design.Colors.textTertiary)
                Text(selectedEmoji.isEmpty ? AppLocale.text(zhHans: "请从下方选择", en: "Choose one below") : selectedEmoji)
                    .font(Design.Fonts.cardTitle(size: 17))
                    .foregroundStyle(Design.Colors.textPrimary)

                // 当选中的图标有 Lottie 动画时，显示动态角标
                if !selectedEmoji.isEmpty, AnimatedEmojiView.hasAnimation(for: selectedEmoji) {
                    HStack(spacing: 3) {
                        Text("⚡")
                            .font(.system(size: 9))
                        Text(AppLocale.text(zhHans: "动态图标", en: "Animated"))
                            .font(.system(size: 10, weight: .medium, design: .rounded))
                    }
                    .foregroundStyle(Design.Colors.accent)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Design.Colors.accent.opacity(0.12))
                    .clipShape(Capsule())
                    .transition(.scale.combined(with: .opacity))
                }
            }
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: selectedEmoji)

            Spacer()
        }
        .padding(Design.Spacing.md)
        .background(Design.Colors.card)
    }

    // MARK: - Animated Content (categorized)

    private var animatedContent: some View {
        Group {
            if isLoadingAnimated {
                VStack(spacing: Design.Spacing.md) {
                    ProgressView()
                    Text(AppLocale.text(zhHans: "加载动态图标…", en: "Loading animated emoji…"))
                        .font(Design.Fonts.label(size: 12))
                        .foregroundStyle(Design.Colors.textTertiary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 60)
            } else if resolvedAnimatedCategories.isEmpty {
                Text(AppLocale.text(zhHans: "没有可用的动态图标", en: "No animated emoji available"))
                    .font(Design.Fonts.label(size: 13))
                    .foregroundStyle(Design.Colors.textTertiary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 60)
            } else {
                VStack(alignment: .leading, spacing: Design.Spacing.lg) {
                    ForEach(resolvedAnimatedCategories, id: \.title) { category in
                        categorySection(title: category.title, items: category.items)
                    }
                }
                .padding(Design.Spacing.md)
            }
        }
    }

    // MARK: - All Emoji Content

    private var allEmojiContent: some View {
        VStack(alignment: .leading, spacing: Design.Spacing.lg) {
            // Static categories
            ForEach(EmojiCatalog.staticCategories, id: \.title) { category in
                categorySection(title: category.title, items: category.items)
            }

            // Custom input row
            customInputSection
        }
        .padding(Design.Spacing.md)
    }

    private func categorySection(
        title: String,
        items: [EmojiItem]
    ) -> some View {
        VStack(alignment: .leading, spacing: Design.Spacing.sm) {
            Text(localizedCategoryTitle(title))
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
            Text(AppLocale.text(zhHans: "输入其他表情", en: "Enter another emoji"))
                .font(Design.Fonts.label(size: 12))
                .foregroundStyle(Design.Colors.textTertiary)
                .padding(.horizontal, 2)

            HStack(spacing: Design.Spacing.sm) {
                TextField(AppLocale.text(zhHans: "点击输入任意 emoji…", en: "Tap to enter any emoji…"), text: $customEmoji)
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
                    // Always static Text — no Lottie in grid for performance
                    Text(item.emoji)
                        .font(.system(size: 34))
                        .frame(width: 48, height: 48)

                    Text(localizedEmojiLabel(item.label))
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
                        .background(Design.Colors.yellowWarning.opacity(0.85))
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

    private func localizedCategoryTitle(_ title: String) -> String {
        guard AppLocale.usesEnglish else { return title }
        return categoryTitleMap[title] ?? title
    }

    private func localizedEmojiLabel(_ label: String) -> String {
        guard AppLocale.usesEnglish else { return label }
        return emojiLabelMap[label] ?? label
    }
}

#Preview {
    @Previewable @State var emoji = "🎯"
    AnimatedEmojiPicker(selectedEmoji: $emoji)
}
