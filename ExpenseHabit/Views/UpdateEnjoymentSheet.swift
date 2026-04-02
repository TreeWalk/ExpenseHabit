import SwiftUI

struct UpdateEnjoymentSheet: View {
    let skill: Hobby
    /// CPH drop from this session — passed only when ending a session
    var sessionDrop: Double? = nil
    /// Called when user confirms ending the session (taps Update)
    var onEndSession: (() -> Void)? = nil
    @Environment(\.dismiss) private var dismiss
    
    @State private var score: Double
    @State private var note: String = ""
    
    init(skill: Hobby, sessionDrop: Double? = nil, onEndSession: (() -> Void)? = nil) {
        self.skill = skill
        self.sessionDrop = sessionDrop
        self.onEndSession = onEndSession
        _score = State(initialValue: Double(skill.valueIndex))
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Design.Spacing.lg) {
                    
                    // Session drop banner — only shown when ending a session
                    if let drop = sessionDrop, drop > 0 {
                        HStack(spacing: Design.Spacing.md) {
                            Image(systemName: "arrow.down.right")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundStyle(Design.Colors.positive)
                            
                            VStack(alignment: .leading, spacing: 2) {
                                Text(AppLocale.text(zhHans: "本次已降低", en: "Reduced this session"))
                                    .font(Design.Fonts.label(size: 11))
                                    .foregroundStyle(Design.Colors.textTertiary)
                                DeltaNumberView(value: drop, showArrow: false)
                            }
                            
                            Spacer()
                            
                            if drop > 0 {
                                EquivalenceView(drop: drop)
                            }
                        }
                        .padding(Design.Spacing.md)
                        .background(Design.Colors.positive.opacity(0.08))
                        .clipShape(RoundedRectangle(cornerRadius: Design.Radius.sm))
                    }
                    
                    EnjoymentSliderView(score: $score)
                        .padding(.top, sessionDrop != nil ? 0 : Design.Spacing.md)
                    
                    // 备注
                    VStack(alignment: .leading, spacing: Design.Spacing.sm) {
                        Text(AppLocale.text(zhHans: "备注 (可选)", en: "Notes (optional)"))
                            .font(Design.Fonts.label())
                            .foregroundStyle(Design.Colors.textSecondary)
                        
                        TextField(AppLocale.text(zhHans: "为什么发生了变化？", en: "Why did it change?"), text: $note)
                            .textFieldStyle(.plain)
                            .padding(Design.Spacing.md)
                            .background(Design.Colors.card)
                            .clipShape(RoundedRectangle(cornerRadius: Design.Radius.sm))
                    }
                }
                .padding(Design.Spacing.md)
            }
            .background(Design.Colors.background)
            .navigationTitle(sessionDrop != nil ? AppLocale.text(zhHans: "练习总结", en: "Session summary") : AppLocale.text(zhHans: "记录心情", en: "Log your feeling"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(AppLocale.text(zhHans: "取消", en: "Cancel")) { dismiss() }
                        .foregroundStyle(Design.Colors.textSecondary)
                        .appleButtonStyle()
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(AppLocale.text(zhHans: "更新", en: "Update")) {
                        save()
                    }
                    .fontWeight(.semibold)
                    .foregroundStyle(scoreColor)
                    .appleButtonStyle()
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
    
    private var scoreColor: Color {
        score >= 8 ? Design.Colors.accent : (score >= 5 ? Design.Colors.positive : Design.Colors.textTertiary)
    }
    
    private var scoreScale: CGFloat {
        1.0 + (CGFloat(score) - 1) * 0.05
    }
    
    private func save() {
        // Finalize session end if this is the end-session flow
        onEndSession?()
        skill.updateEnjoyment(score: Int(score), note: note.trimmingCharacters(in: .whitespaces).isEmpty ? nil : note)
        dismiss()
    }
}
