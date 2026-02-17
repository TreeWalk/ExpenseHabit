import SwiftUI

struct UpdateEnjoymentSheet: View {
    let hobby: Hobby
    @Environment(\.dismiss) private var dismiss
    
    @State private var score: Double
    @State private var note: String = ""
    
    init(hobby: Hobby) {
        self.hobby = hobby
        _score = State(initialValue: Double(hobby.valueIndex))
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: Design.Spacing.lg) {
                // 当前分数显示
                VStack(spacing: Design.Spacing.sm) {
                    Text("\(Int(score))")
                        .font(Design.Fonts.zenNumber(size: 64))
                        .foregroundStyle(scoreColor)
                        .scaleEffect(scoreScale)
                        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: score)
                    
                    Text("当前爽感")
                        .font(Design.Fonts.label(size: 13))
                        .foregroundStyle(Design.Colors.textSecondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, Design.Spacing.xl)
                
                // 滑块
                VStack(spacing: Design.Spacing.md) {
                    HStack {
                        Image(systemName: "face.dashed")
                        Slider(value: $score, in: 1...10, step: 1)
                            .tint(scoreColor)
                        Image(systemName: "face.smiling.inverse")
                    }
                    .font(.system(size: 20))
                    .foregroundStyle(scoreColor)
                    
                    HStack {
                        Text("无感")
                        Spacer()
                        Text("极度热爱")
                    }
                    .font(Design.Fonts.label(size: 11))
                    .foregroundStyle(Design.Colors.textTertiary)
                }
                .padding(Design.Spacing.lg)
                .background(Design.Colors.card)
                .clipShape(RoundedRectangle(cornerRadius: Design.Radius.md))
                
                // 备注
                VStack(alignment: .leading, spacing: Design.Spacing.sm) {
                    Text("备注 (可选)")
                        .font(Design.Fonts.label())
                        .foregroundStyle(Design.Colors.textSecondary)
                    
                    TextField("为什么发生了变化？", text: $note)
                        .textFieldStyle(.plain)
                        .padding(Design.Spacing.md)
                        .background(Design.Colors.card)
                        .clipShape(RoundedRectangle(cornerRadius: Design.Radius.sm))
                }
                
                Spacer()
            }
            .padding(Design.Spacing.md)
            .background(Design.Colors.background.ignoresSafeArea())
            .navigationTitle("调整爽感")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                        .foregroundStyle(Design.Colors.textSecondary)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("更新") {
                        save()
                    }
                    .fontWeight(.semibold)
                    .foregroundStyle(scoreColor)
                }
            }
        }
        .presentationDetents([.medium])
    }
    
    private var scoreColor: Color {
        score >= 8 ? Design.Colors.accent : (score >= 5 ? Design.Colors.positive : Design.Colors.textTertiary)
    }
    
    private var scoreScale: CGFloat {
        1.0 + (CGFloat(score) - 1) * 0.05
    }
    
    private func save() {
        hobby.updateEnjoyment(score: Int(score), note: note.trimmingCharacters(in: .whitespaces).isEmpty ? nil : note)
        dismiss()
    }
}
