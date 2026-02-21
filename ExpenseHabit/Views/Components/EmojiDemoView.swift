import SwiftUI

struct EmojiDemoView: View {
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 32) {
                    
                    // MARK: - Section 1: Handwritten Lottie JSON
                    demoSection(title: "1. 手写 Lottie JSON", subtitle: "兼容现有 AnimatedEmojiView (emoji_2b50.json)") {
                        VStack(spacing: 12) {
                            AnimatedEmojiView(emoji: "⭐", size: 100)
                            Text("⭐ (星星)")
                                .font(.headline)
                            Text("通过 JSON 关键帧驱动，完全矢量")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    
                    Divider()
                    
                    // MARK: - Section 2: Native SwiftUI Canvas
                    demoSection(title: "2. 纯 SwiftUI Canvas", subtitle: "无需依赖，性能极高 (NativeEmojiAnimations.swift)") {
                        HStack(spacing: 40) {
                            VStack {
                                StarEmojiView(size: 80)
                                Text("Canvas ⭐")
                                    .font(.caption)
                            }
                            
                            VStack {
                                FireEmojiView(size: 80)
                                Text("Canvas 🔥")
                                    .font(.caption)
                            }
                        }
                    }
                    
                    Divider()
                    
                    // MARK: - Section 3: Comparison with default Noto
                    demoSection(title: "3. 对比现有 Lottie", subtitle: "项目中现有的 Google Noto 动画") {
                        HStack(spacing: 20) {
                            AnimatedEmojiView(emoji: "🔥", size: 50)
                            AnimatedEmojiView(emoji: "🌱", size: 50)
                            AnimatedEmojiView(emoji: "⚡", size: 50)
                            AnimatedEmojiView(emoji: "🎯", size: 50)
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("动画表情演示")
            .background(Color(uiColor: .systemGroupedBackground))
        }
    }
    
    private func demoSection<Content: View>(title: String, subtitle: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.title3.bold())
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            
            content()
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color(uiColor: .secondarySystemGroupedBackground))
                .clipShape(RoundedRectangle(cornerRadius: 16))
        }
    }
}

#Preview {
    EmojiDemoView()
}
