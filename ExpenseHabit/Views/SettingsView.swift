import PhotosUI
import SwiftData
import SwiftUI
import UIKit

struct SettingsView: View {
    @Query(sort: \Hobby.createdAt, order: .reverse) private var hobbies: [Hobby]
    @Query private var budgetList: [BudgetSettings]
    @AppStorage("appLanguage") private var appLanguage: String = ""
    @AppStorage(AppSettings.liveActivityEnabledKey) private var liveActivityEnabled: Bool = true
    @AppStorage(AppSettings.profileAvatarDataKey) private var profileAvatarData: Data = Data()

    @State private var showsSettingsPage = false
    
    private let orbitSize: CGFloat = 268
    private let compactCardPadding: CGFloat = 14
    private let summaryCardMinHeight: CGFloat = 58

    private let summaryColumns = [
        GridItem(.flexible(), spacing: Design.Spacing.sm),
        GridItem(.flexible(), spacing: Design.Spacing.sm)
    ]

    private var budget: BudgetSettings? {
        budgetList.first
    }

    private var monthlyBudgetValue: Double {
        budget?.monthlyBudget ?? 5000
    }

    private var currentMonthSpentValue: Double {
        budget?.currentMonthSpent ?? 0
    }

    private var remainingBudgetValue: Double {
        budget?.remaining ?? monthlyBudgetValue
    }

    private var usageRatioValue: Double {
        budget?.usageRatio ?? 0
    }

    private var budgetTrafficLight: TrafficLight {
        budget?.trafficLight ?? .green
    }

    private var activeHobbyCount: Int {
        hobbies.filter(\.isSessionActive).count
    }

    private var orbitingHobbies: [Hobby] {
        hobbies.sorted {
            if $0.isSessionActive != $1.isSessionActive {
                return $0.isSessionActive && !$1.isSessionActive
            }
            return $0.createdAt > $1.createdAt
        }
    }

    private var currentLanguageLabel: String {
        switch appLanguage {
        case "zh-Hans":
            AppLocale.text(zhHans: "中文", en: "Chinese")
        case "en":
            "English"
        default:
            AppLocale.text(zhHans: "跟随系统", en: "System")
        }
    }

    private var appVersionLabel: String {
        let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0"
        return "v\(version)"
    }

    private var budgetStatusText: String {
        budget?.statusMessage ?? String(localized: "Buy it if you love it", bundle: AppLocale.bundle)
    }

    private var trafficLightColor: Color {
        switch budgetTrafficLight {
        case .green:
            return Design.Colors.positive
        case .yellow:
            return Design.Colors.yellowWarning
        case .red:
            return Design.Colors.accent
        }
    }

    var body: some View {
        ZStack {
            backgroundLayer
                .ignoresSafeArea()

            ScrollView {
                VStack(spacing: Design.Spacing.sm) {
                    profileHeroCard
                    summaryGrid
                    budgetStatusCard
                    monthlyStatsCard
                }
                .padding(.horizontal, Design.Spacing.md)
                .padding(.top, Design.Spacing.xs)
                .padding(.bottom, Design.Spacing.lg)
            }
            .scrollIndicators(.hidden)
        }
        .navigationTitle(AppLocale.text(zhHans: "个人", en: "Profile"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    HapticManager.buttonTapped()
                    showsSettingsPage = true
                } label: {
                    Image(systemName: "gearshape.fill")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(Design.Colors.textPrimary)
                        .frame(width: 34, height: 34)
                        .background(.ultraThinMaterial)
                        .clipShape(Circle())
                        .overlay(
                            Circle()
                                .stroke(Design.Colors.cardBorder.opacity(0.4), lineWidth: 0.6)
                        )
                }
                .accessibilityLabel(AppLocale.text(zhHans: "打开设置页面", en: "Open settings"))
                .appleButtonStyle()
            }
        }
        .navigationDestination(isPresented: $showsSettingsPage) {
            ProfileSettingsDetailView()
        }
    }

    private var backgroundLayer: some View {
        ZStack {
            Design.Colors.background

            Circle()
                .fill(Design.Colors.accent.opacity(0.08))
                .frame(width: 260, height: 260)
                .blur(radius: 70)
                .offset(x: -110, y: -250)

            Circle()
                .fill(Design.Colors.positive.opacity(0.05))
                .frame(width: 220, height: 220)
                .blur(radius: 80)
                .offset(x: 120, y: 320)
        }
    }

    private var profileHeroCard: some View {
        VStack(spacing: 0) {
            ProfileOrbitView(
                hobbies: orbitingHobbies,
                contentSize: orbitSize,
                profileAvatarData: $profileAvatarData
            )
                .frame(maxWidth: .infinity)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 4)
        .padding(.bottom, 4)
    }

    private var summaryGrid: some View {
        LazyVGrid(columns: summaryColumns, spacing: 6) {
            summaryCard(
                title: AppLocale.text(zhHans: "爱好数量", en: "Hobbies"),
                value: "\(hobbies.count)",
                subtitle: hobbies.isEmpty
                    ? AppLocale.text(zhHans: "还没有添加", en: "None yet")
                    : AppLocale.text(zhHans: "已加入轨道", en: "In orbit")
            )

            summaryCard(
                title: AppLocale.text(zhHans: "进行中", en: "Active"),
                value: "\(activeHobbyCount)",
                subtitle: activeHobbyCount == 0
                    ? AppLocale.text(zhHans: "当前没有计时", en: "No active sessions")
                    : AppLocale.text(zhHans: "正在专注中", en: "In progress")
            )

            summaryCard(
                title: AppLocale.text(zhHans: "语言", en: "Language"),
                value: currentLanguageLabel,
                subtitle: AppLocale.text(zhHans: "应用显示语言", en: "App display language")
            )

            summaryCard(
                title: AppLocale.text(zhHans: "灵动岛", en: "Live Activity"),
                value: liveActivityEnabled
                    ? AppLocale.text(zhHans: "开启", en: "On")
                    : AppLocale.text(zhHans: "关闭", en: "Off"),
                subtitle: AppLocale.text(zhHans: "实时活动状态", en: "Live status")
            )
        }
    }

    private var budgetStatusCard: some View {
        VStack(spacing: 10) {
            HStack(spacing: 10) {
                TrafficLightView(status: budgetTrafficLight, size: 14)

                VStack(alignment: .leading, spacing: 2) {
                    Text(budgetStatusText)
                        .font(Design.Fonts.cardTitle(size: 14))
                        .foregroundStyle(trafficLightColor)
                        .lineLimit(1)
                        .minimumScaleFactor(0.85)

                    Text("Monthly Budget: ¥\(displayNumber(monthlyBudgetValue))")
                        .font(Design.Fonts.label(size: 11))
                        .foregroundStyle(Design.Colors.textSecondary)
                }

                Spacer()
            }

            progressBar(usageRatioValue)

            HStack {
                Text("Cost ¥\(displayNumber(currentMonthSpentValue))")
                    .font(Design.Fonts.label(size: 11))
                    .foregroundStyle(Design.Colors.textSecondary)
                Spacer()
                Text("Remaining ¥\(displayNumber(remainingBudgetValue))")
                    .font(Design.Fonts.label(size: 11))
                    .foregroundStyle(budgetTrafficLight == .green ? Design.Colors.positive : Design.Colors.accent)
            }
        }
        .compactSurfaceCard(padding: compactCardPadding)
    }

    private var monthlyStatsCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("This Month")
                .font(Design.Fonts.label(size: 12))
                .foregroundStyle(Design.Colors.textSecondary)

            HStack(spacing: 10) {
                statItem(
                    label: "Usage",
                    value: "\(Int(min(usageRatioValue * 100, 999)))%",
                    color: trafficLightColor
                )

                Divider()
                    .frame(height: 32)

                statItem(
                    label: "Cost",
                    value: "¥\(displayNumber(currentMonthSpentValue))",
                    color: Design.Colors.textPrimary
                )

                Divider()
                    .frame(height: 32)

                statItem(
                    label: "Remaining",
                    value: "¥\(displayNumber(remainingBudgetValue))",
                    color: budgetTrafficLight == .green ? Design.Colors.positive : Design.Colors.accent
                )
            }
        }
        .compactSurfaceCard(padding: compactCardPadding)
    }

    private func summaryCard(title: String, value: String, subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(title)
                    .font(Design.Fonts.label(size: 10))
                    .foregroundStyle(Design.Colors.textSecondary)
                    .lineLimit(1)

                Spacer(minLength: 4)

                Text(value)
                    .font(Design.Fonts.cardTitle(size: 15))
                    .foregroundStyle(Design.Colors.textPrimary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.72)
                    .monospacedDigit()
            }

            Text(subtitle)
                .font(Design.Fonts.label(size: 9))
                .foregroundStyle(Design.Colors.textSecondary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .frame(minHeight: summaryCardMinHeight, alignment: .center)
        .padding(.horizontal, 12)
        .padding(.vertical, 9)
        .background(Design.Colors.cardElevated)
        .clipShape(RoundedRectangle(cornerRadius: Design.Radius.md))
        .overlay(
            RoundedRectangle(cornerRadius: Design.Radius.md)
                .stroke(Design.Colors.cardBorder.opacity(0.5), lineWidth: 0.5)
        )
        .shadow(color: .black.opacity(0.06), radius: 12, x: 0, y: 4)
    }

    private func statItem(label: LocalizedStringKey, value: String, color: Color) -> some View {
        VStack(spacing: 3) {
            Text(value)
                .font(Design.Fonts.delta(size: 14))
                .foregroundStyle(color)
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.72)
            Text(label)
                .font(Design.Fonts.label(size: 10))
                .foregroundStyle(Design.Colors.textSecondary)
        }
        .frame(maxWidth: .infinity)
    }

    private func progressBar(_ progress: Double) -> some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 4)
                    .fill(Design.Colors.dotInactive)
                    .frame(height: 6)

                RoundedRectangle(cornerRadius: 4)
                    .fill(trafficLightColor)
                    .frame(
                        width: min(geometry.size.width * progress, geometry.size.width),
                        height: 6
                    )
                    .animation(.spring(response: 0.5, dampingFraction: 0.74), value: progress)
            }
        }
        .frame(height: 6)
    }

    private func displayNumber(_ value: Double) -> String {
        value.formatted(.number.precision(.fractionLength(0)))
    }
}

private struct CompactSurfaceCardModifier: ViewModifier {
    let padding: CGFloat

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(Design.Colors.card)
            .clipShape(.rect(cornerRadius: Design.Radius.md))
            .overlay(
                RoundedRectangle(cornerRadius: Design.Radius.md)
                    .stroke(Design.Colors.cardBorder.opacity(0.5), lineWidth: 0.5)
            )
            .shadow(color: .black.opacity(0.06), radius: 12, x: 0, y: 4)
    }
}

private extension View {
    func compactSurfaceCard(padding: CGFloat) -> some View {
        modifier(CompactSurfaceCardModifier(padding: padding))
    }
}

struct ProfileSettingsDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var budgetList: [BudgetSettings]
    @AppStorage("appLanguage") private var appLanguage: String = ""
    @AppStorage(AppSettings.liveActivityEnabledKey) private var liveActivityEnabled: Bool = true
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false

    @State private var budgetText: String = ""

    @FocusState private var isBudgetFieldFocused: Bool

    private var budget: BudgetSettings? {
        budgetList.first
    }

    private var monthlyBudgetValue: Double {
        budget?.monthlyBudget ?? 5000
    }

    private var appVersionLabel: String {
        let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0"
        return "v\(version)"
    }

    var body: some View {
        ZStack {
            Design.Colors.background
                .ignoresSafeArea()
                .contentShape(Rectangle())
                .onTapGesture {
                    isBudgetFieldFocused = false
                }

            ScrollView {
                VStack(spacing: Design.Spacing.md) {
                    budgetConfigCard
                    themeCard
                    languageCard
                    liveActivityCard
                    aboutCard
                }
                .padding(Design.Spacing.md)
                .padding(.bottom, Design.Spacing.xxl)
            }
            .scrollIndicators(.hidden)
            .scrollDismissesKeyboard(.interactively)
        }
        .navigationTitle(AppLocale.text(zhHans: "设置", en: "Settings"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if isBudgetFieldFocused {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(AppLocale.text(zhHans: "完成", en: "Done")) {
                        HapticManager.buttonTapped()
                        isBudgetFieldFocused = false
                    }
                    .fontWeight(.semibold)
                }
            }

            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button(AppLocale.text(zhHans: "完成", en: "Done")) {
                    HapticManager.buttonTapped()
                    isBudgetFieldFocused = false
                }
                .fontWeight(.semibold)
                .foregroundStyle(Design.Colors.accent)
            }
        }
        .onAppear {
            ensureBudgetExists()
            budgetText = plainNumber(monthlyBudgetValue)
        }
        .onChange(of: monthlyBudgetValue) { _, newValue in
            guard !isBudgetFieldFocused else { return }
            budgetText = plainNumber(newValue)
        }
    }

    private var budgetConfigCard: some View {
        VStack(alignment: .leading, spacing: Design.Spacing.md) {
            Text(AppLocale.text(zhHans: "月度溢价额度", en: "Monthly Budget Cap"))
                .font(Design.Fonts.label())
                .foregroundStyle(Design.Colors.textSecondary)

            HStack(spacing: Design.Spacing.sm) {
                Text("¥")
                    .font(Design.Fonts.delta(size: 20))
                    .foregroundStyle(Design.Colors.textSecondary)

                TextField("5000", text: $budgetText)
                    .textFieldStyle(.plain)
                    .keyboardType(.decimalPad)
                    .focused($isBudgetFieldFocused)
                    .font(Design.Fonts.delta(size: 24))
                    .foregroundStyle(Design.Colors.textPrimary)
                    .onChange(of: budgetText) { _, newValue in
                        guard let value = Double(newValue), value > 0 else { return }
                        budget?.monthlyBudget = value
                    }
            }
            .padding(Design.Spacing.md)
            .background(Design.Colors.background)
            .clipShape(.rect(cornerRadius: Design.Radius.sm))

            Text(AppLocale.text(zhHans: "超出额度后会显示红色警告，并在录入时提醒。", en: "You'll see a red warning once you go over budget, and new entries will be flagged."))
                .font(Design.Fonts.label(size: 11))
                .foregroundStyle(Design.Colors.textTertiary)
        }
        .bentoCard()
    }

    private var themeCard: some View {
        VStack(alignment: .leading, spacing: Design.Spacing.md) {
            Text(String(localized: "主题色", bundle: AppLocale.bundle))
                .font(Design.Fonts.label())
                .foregroundStyle(Design.Colors.textSecondary)

            HStack(spacing: Design.Spacing.sm) {
                Image(systemName: "sun.max.fill")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Design.Colors.accent)
                    .frame(width: 28, height: 28)
                    .background(
                        Circle()
                            .fill(Design.Colors.accent.opacity(0.12))
                    )

                VStack(alignment: .leading, spacing: 2) {
                    Text(ColorTheme.warmCream.name)
                        .font(Design.Fonts.cardTitle(size: 14))
                        .foregroundStyle(Design.Colors.textPrimary)
                    Text(AppLocale.text(zhHans: "当前版本固定主题，不支持切换。", en: "The current version uses a fixed theme and does not support switching."))
                        .font(Design.Fonts.label(size: 11))
                        .foregroundStyle(Design.Colors.textTertiary)
                }

                Spacer()
            }
        }
        .bentoCard()
    }

    private var languageCard: some View {
        VStack(alignment: .leading, spacing: Design.Spacing.md) {
            Text(AppLocale.text(zhHans: "语言", en: "Language"))
                .font(Design.Fonts.label())
                .foregroundStyle(Design.Colors.textSecondary)

            HStack(spacing: Design.Spacing.sm) {
                languageButton(
                    label: AppLocale.text(zhHans: "跟随系统", en: "System"),
                    value: ""
                )
                languageButton(
                    label: AppLocale.text(zhHans: "中文", en: "Chinese"),
                    value: "zh-Hans"
                )
                languageButton(
                    label: "English",
                    value: "en"
                )
            }
        }
        .bentoCard()
    }

    private var liveActivityCard: some View {
        VStack(alignment: .leading, spacing: Design.Spacing.md) {
            Text(AppLocale.text(zhHans: "灵动岛显示", en: "Live Activity"))
                .font(Design.Fonts.label())
                .foregroundStyle(Design.Colors.textSecondary)

            Toggle(isOn: $liveActivityEnabled) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(AppLocale.text(zhHans: "显示进行中的技能", en: "Show active skills"))
                        .font(Design.Fonts.body(size: 15))
                        .foregroundStyle(Design.Colors.textPrimary)
                    Text(AppLocale.text(zhHans: "关闭后，不再显示灵动岛和锁屏实时活动。", en: "When turned off, Live Activity will no longer appear in Dynamic Island or on the Lock Screen."))
                        .font(Design.Fonts.label(size: 11))
                        .foregroundStyle(Design.Colors.textTertiary)
                }
            }
            .tint(Design.Colors.accent)
            .onChange(of: liveActivityEnabled) { _, isEnabled in
                HapticManager.selectionChanged()
                if !isEnabled {
                    LiveActivityManager.shared.cleanupStaleActivities()
                }
            }
        }
        .bentoCard()
    }

    private var aboutCard: some View {
        VStack(alignment: .leading, spacing: Design.Spacing.sm) {
            Text(AppLocale.text(zhHans: "关于", en: "About"))
                .font(Design.Fonts.label())
                .foregroundStyle(Design.Colors.textSecondary)

            HStack(spacing: Design.Spacing.md) {
                Image("LogoMono")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 40, height: 40)
                    .clipShape(.rect(cornerRadius: 8))

                VStack(alignment: .leading, spacing: 2) {
                    Text("SkillCost")
                        .font(Design.Fonts.cardTitle(size: 16))
                        .foregroundStyle(Design.Colors.textPrimary)
                    Text(appVersionLabel)
                        .font(Design.Fonts.label(size: 12))
                        .foregroundStyle(Design.Colors.textTertiary)
                }
            }

            Text(AppLocale.text(zhHans: "算法 + 数据结构 = 热爱管理\n消除模糊，量化价值。", en: "Algorithms + data structures = hobby management.\nReduce ambiguity and quantify value."))
                .font(Design.Fonts.label(size: 12))
                .foregroundStyle(Design.Colors.textTertiary)

            Divider()
                .padding(.vertical, Design.Spacing.xs)

            VStack(alignment: .leading, spacing: 6) {
                Text("CPH 计算规则")
                    .font(Design.Fonts.label(size: 11))
                    .foregroundStyle(Design.Colors.textSecondary)
                    .fontWeight(.medium)

                Text("CPH 使用真实数据计算：总成本 / 有效时长。")
                    .font(Design.Fonts.label(size: 11))
                    .foregroundStyle(Design.Colors.textTertiary)

                Text("冷启动阶段仅做分母保护：时长不足 \(Int(Hobby.cphDataCollectionHours))h 时，按 \(Int(Hobby.cphDataCollectionHours))h 计算。")
                    .font(Design.Fonts.label(size: 11))
                    .foregroundStyle(Design.Colors.textTertiary)

                Text("超过 \(Int(Hobby.cphDataCollectionHours))h 后，直接按真实时长计算真实 CPH。")
                    .font(Design.Fonts.label(size: 11))
                    .foregroundStyle(Design.Colors.textTertiary)
            }

            Divider()
                .padding(.vertical, Design.Spacing.xs)

            Button {
                HapticManager.selectionChanged()
                hasCompletedOnboarding = false
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: "arrow.counterclockwise")
                        .font(.system(size: 11))
                    Text(AppLocale.text(zhHans: "重发引导页 (测试)", en: "Replay onboarding (test)"))
                }
                .font(Design.Fonts.label(size: 11))
                .foregroundStyle(Design.Colors.textSecondary)
            }
            .buttonStyle(.plain)

            VStack(alignment: .leading, spacing: 4) {
                Text(AppLocale.text(zhHans: "动态表情", en: "Animated emoji"))
                    .font(Design.Fonts.label(size: 11))
                    .foregroundStyle(Design.Colors.textSecondary)
                    .fontWeight(.medium)

                Link(destination: URL(string: "https://googlefonts.github.io/noto-emoji-animation/")!) {
                    HStack(spacing: 4) {
                        Text("Noto Emoji Animation by Google")
                            .font(Design.Fonts.label(size: 11))
                            .foregroundStyle(Design.Colors.accent)
                        Image(systemName: "arrow.up.right")
                            .font(.system(size: 9))
                            .foregroundStyle(Design.Colors.accent)
                    }
                }

                Text("Licensed under CC BY 4.0")
                    .font(Design.Fonts.label(size: 10))
                    .foregroundStyle(Design.Colors.textTertiary)
            }
        }
        .bentoCard()
    }

    private func languageButton(label: String, value: String) -> some View {
        Button {
            HapticManager.selectionChanged()
            appLanguage = value
        } label: {
            VStack(spacing: 4) {
                Text(label)
                    .font(Design.Fonts.cardTitle(size: 14))
                    .foregroundStyle(appLanguage == value ? Design.Colors.textPrimary : Design.Colors.textTertiary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, Design.Spacing.md)
            .background(
                RoundedRectangle(cornerRadius: Design.Radius.sm)
                    .fill(appLanguage == value ? Design.Colors.accent.opacity(0.1) : Design.Colors.background)
            )
            .overlay(
                RoundedRectangle(cornerRadius: Design.Radius.sm)
                    .stroke(
                        appLanguage == value ? Design.Colors.accent.opacity(0.4) : Design.Colors.cardBorder.opacity(0.3),
                        lineWidth: appLanguage == value ? 1.5 : 0.5
                    )
            )
        }
        .appleButtonStyle()
    }

    private func ensureBudgetExists() {
        if budgetList.isEmpty {
            modelContext.insert(BudgetSettings())
        }
    }

    private func plainNumber(_ value: Double) -> String {
        value.formatted(.number.grouping(.never).precision(.fractionLength(0)))
    }

}

struct ProfileOrbitView: View {
    let hobbies: [Hobby]
    var contentSize: CGFloat = 244
    @Binding var profileAvatarData: Data

    @State private var selectedAvatarItem: PhotosPickerItem?

    private let orbitSpeeds: [Double] = [18, -11, 7]
    
    private var orbitDiameters: [CGFloat] {
        [
            contentSize * 0.58,
            contentSize * 0.8,
            contentSize * 1.02
        ]
    }

    private var orbitRadii: [CGFloat] {
        orbitDiameters.map { $0 / 2 }
    }

    private var displayedHobbies: [Hobby] {
        hobbies
    }

    private var orbitSlots: [OrbitSlot] {
        guard !displayedHobbies.isEmpty else { return [] }

        var ringTotals = Array(repeating: 0, count: orbitRadii.count)
        for index in displayedHobbies.indices {
            ringTotals[index % orbitRadii.count] += 1
        }

        var ringOffsets = Array(repeating: 0, count: orbitRadii.count)
        return displayedHobbies.enumerated().map { index, hobby in
            let ringIndex = index % orbitRadii.count
            let slot = OrbitSlot(
                hobby: hobby,
                ringIndex: ringIndex,
                positionInRing: ringOffsets[ringIndex],
                totalInRing: max(ringTotals[ringIndex], 1)
            )
            ringOffsets[ringIndex] += 1
            return slot
        }
    }

    private var avatarImage: UIImage? {
        guard !profileAvatarData.isEmpty else { return nil }
        return UIImage(data: profileAvatarData)
    }

    private var hasCustomAvatar: Bool {
        avatarImage != nil
    }

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in
            let elapsed = timeline.date.timeIntervalSinceReferenceDate

            ZStack {
                orbitBackground

                if orbitSlots.isEmpty {
                    placeholderOrbits(elapsed: elapsed)
                } else {
                    ForEach(orbitSlots) { slot in
                        OrbitingHobbyBadge(
                            hobby: slot.hobby,
                            angleDegrees: angleDegrees(for: slot, elapsed: elapsed),
                            radius: orbitRadii[slot.ringIndex]
                        )
                    }
                }

                centerAvatar
            }
            .frame(width: contentSize, height: contentSize)
        }
        .task(id: selectedAvatarItem) {
            await loadSelectedAvatar()
        }
    }

    private var orbitBackground: some View {
        ZStack {
            Circle()
                .stroke(Design.Colors.orbitLine.opacity(0.22), lineWidth: 1.7)
                .frame(width: orbitDiameters[0], height: orbitDiameters[0])

            Circle()
                .stroke(Design.Colors.orbitLine.opacity(0.16), style: StrokeStyle(lineWidth: 1.6, dash: [7, 8]))
                .frame(width: orbitDiameters[1], height: orbitDiameters[1])

            Circle()
                .stroke(Design.Colors.orbitLine.opacity(0.1), style: StrokeStyle(lineWidth: 1.4, dash: [5, 8]))
                .frame(width: orbitDiameters[2], height: orbitDiameters[2])
        }
    }

    private var centerAvatar: some View {
        PhotosPicker(selection: $selectedAvatarItem, matching: .images) {
            ZStack(alignment: .bottomTrailing) {
                avatarArtwork

                Image(systemName: "camera.fill")
                    .font(.system(size: contentSize * 0.032, weight: .semibold))
                    .foregroundStyle(Design.Colors.card)
                    .frame(width: contentSize * 0.1, height: contentSize * 0.1)
                    .background(Design.Colors.textPrimary.opacity(0.82))
                    .clipShape(Circle())
                    .offset(x: contentSize * 0.008, y: contentSize * 0.008)
            }
            .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .contextMenu {
            if hasCustomAvatar {
                Button(role: .destructive) {
                    profileAvatarData = Data()
                } label: {
                    Label(
                        AppLocale.text(zhHans: "移除头像", en: "Remove Avatar"),
                        systemImage: "trash"
                    )
                }
            }
        }
        .accessibilityLabel(
            AppLocale.text(zhHans: "选择头像", en: "Choose profile photo")
        )
    }

    private var avatarArtwork: some View {
        Group {
            if let avatarImage {
                Image(uiImage: avatarImage)
                    .resizable()
                    .scaledToFill()
            } else {
                DefaultProfileAvatar(size: contentSize * 0.38)
            }
        }
        .frame(width: contentSize * 0.38, height: contentSize * 0.38)
        .clipShape(Circle())
        .shadow(color: .black.opacity(0.18), radius: 14, x: 0, y: 6)
    }

    @ViewBuilder
    private func placeholderOrbits(elapsed: TimeInterval) -> some View {
        ForEach(0..<6, id: \.self) { index in
            let radius = orbitRadii[index % orbitRadii.count]
            let angle = Double(index) / 6.0 * 360.0 + elapsed * orbitSpeeds[index % orbitSpeeds.count]

            Circle()
                .fill(Design.Colors.orbitLine.opacity(0.42))
                .frame(width: 8, height: 8)
                .offset(
                    x: CGFloat(cos(angle * .pi / 180.0)) * radius,
                    y: CGFloat(sin(angle * .pi / 180.0)) * radius
                )
        }
    }

    @MainActor
    private func loadSelectedAvatar() async {
        guard let selectedAvatarItem else { return }
        defer { self.selectedAvatarItem = nil }

        guard
            let rawData = try? await selectedAvatarItem.loadTransferable(type: Data.self),
            let processedData = ProfileAvatarImageProcessor.makeAvatarData(from: rawData)
        else {
            return
        }

        profileAvatarData = processedData
    }

    private func angleDegrees(for slot: OrbitSlot, elapsed: TimeInterval) -> Double {
        let base = Double(slot.positionInRing) / Double(slot.totalInRing) * 360.0
        return base + elapsed * orbitSpeeds[slot.ringIndex]
    }

    private struct OrbitSlot: Identifiable {
        let hobby: Hobby
        let ringIndex: Int
        let positionInRing: Int
        let totalInRing: Int

        var id: String {
            String(describing: hobby.persistentModelID)
        }
    }
}

private struct DefaultProfileAvatar: View {
    let size: CGFloat

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Design.Colors.cardElevated,
                    Design.Colors.accent.opacity(0.18)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            Circle()
                .fill(Design.Colors.card.opacity(0.38))
                .frame(width: size * 0.92, height: size * 0.92)
                .offset(y: size * 0.02)

            VStack(spacing: 0) {
                Circle()
                    .fill(Design.Colors.textSecondary)
                    .frame(width: size * 0.27, height: size * 0.27)
                    .offset(y: size * 0.05)

                RoundedRectangle(cornerRadius: size * 0.18, style: .continuous)
                    .fill(Design.Colors.textSecondary)
                    .frame(width: size * 0.45, height: size * 0.33)
                    .offset(y: -size * 0.01)
            }

            Circle()
                .stroke(Design.Colors.card.opacity(0.45), lineWidth: size * 0.018)
        }
    }
}

private struct OrbitingHobbyBadge: View {
    let hobby: Hobby
    let angleDegrees: Double
    let radius: CGFloat
    
    private var badgeSize: CGFloat {
        max(26, min(30, radius * 0.24))
    }

    var body: some View {
        let radians = angleDegrees * .pi / 180.0

        AnimatedEmojiView(
            emoji: hobby.displayEmoji,
            size: badgeSize,
            isAnimating: hobby.isSessionActive && !hobby.isPaused
        )
        .shadow(
            color: hobby.isSessionActive
                ? Design.Colors.positive.opacity(0.28)
                : .black.opacity(0.08),
            radius: hobby.isSessionActive ? 8 : 4,
            x: 0,
            y: 2
        )
        .offset(
            x: CGFloat(cos(radians)) * radius,
            y: CGFloat(sin(radians)) * radius
        )
    }
}

private enum ProfileAvatarImageProcessor {
    static func makeAvatarData(from rawData: Data) -> Data? {
        guard let image = UIImage(data: rawData) else { return nil }

        let maxDimension: CGFloat = 512
        let originalSize = image.size
        let longestEdge = max(originalSize.width, originalSize.height)
        let scale = min(maxDimension / max(longestEdge, 1), 1)
        let targetSize = CGSize(
            width: max(originalSize.width * scale, 1),
            height: max(originalSize.height * scale, 1)
        )

        let rendererFormat = UIGraphicsImageRendererFormat.default()
        rendererFormat.scale = 1
        rendererFormat.opaque = false

        let renderedImage = UIGraphicsImageRenderer(size: targetSize, format: rendererFormat).image { _ in
            image.draw(in: CGRect(origin: .zero, size: targetSize))
        }

        return renderedImage.jpegData(compressionQuality: 0.82)
    }
}

struct TrafficLightView: View {
    let status: TrafficLight
    let size: CGFloat

    var body: some View {
        HStack(spacing: size * 0.3) {
            Circle()
                .fill(status == .green ? Design.Colors.positive : Design.Colors.dotInactive)
                .frame(width: size, height: size)
            Circle()
                .fill(status == .yellow ? Design.Colors.yellowWarning : Design.Colors.dotInactive)
                .frame(width: size, height: size)
            Circle()
                .fill(status == .red ? Design.Colors.accent : Design.Colors.dotInactive)
                .frame(width: size, height: size)
        }
    }
}
