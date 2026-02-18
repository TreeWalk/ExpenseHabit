import SwiftUI
import UIKit

/// A UITextField subclass that forces the emoji keyboard
private class UIEmojiTextField: UITextField {
    private static var cachedEmojiInputMode: UITextInputMode?
    
    override var textInputMode: UITextInputMode? {
        if let cachedEmojiInputMode = Self.cachedEmojiInputMode {
            return cachedEmojiInputMode
        }
        if let mode = UITextInputMode.activeInputModes.first(where: { $0.primaryLanguage == "emoji" }) {
            Self.cachedEmojiInputMode = mode
            return mode
        }
        return super.textInputMode
    }
    
    override var textInputContextIdentifier: String? { "" }
}

/// SwiftUI wrapper that presents an emoji-only keyboard
struct EmojiTextField: UIViewRepresentable {
    @Binding var text: String
    @Binding var isFirstResponder: Bool
    var onEmojiSelected: (() -> Void)?
    
    func makeUIView(context: Context) -> UITextField {
        let textField = UIEmojiTextField()
        textField.delegate = context.coordinator
        textField.text = text
        textField.textAlignment = .center
        textField.font = UIFont.systemFont(ofSize: 48)
        textField.tintColor = .clear
        textField.backgroundColor = .clear
        textField.borderStyle = .none
        // Make invisible — we only want the keyboard
        textField.textColor = .clear
        return textField
    }
    
    func updateUIView(_ uiView: UITextField, context: Context) {
        if uiView.text != text {
            uiView.text = text
        }
        
        if isFirstResponder, !uiView.isFirstResponder {
            uiView.becomeFirstResponder()
        } else if !isFirstResponder, uiView.isFirstResponder {
            uiView.resignFirstResponder()
        }
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, UITextFieldDelegate {
        let parent: EmojiTextField
        
        init(_ parent: EmojiTextField) {
            self.parent = parent
        }
        
        func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
            // Only accept emoji characters (single grapheme cluster)
            guard !string.isEmpty else { return false }
            
            // Take only the first character
            let emoji = String(string.prefix(1))
            
            // Verify it's actually an emoji
            if emoji.unicodeScalars.first?.properties.isEmoji == true {
                parent.text = emoji
                textField.text = emoji
                
                parent.isFirstResponder = false
                parent.onEmojiSelected?()
            }
            
            return false
        }
    }
}

/// A styled emoji picker button that shows the current emoji and triggers the emoji keyboard
struct EmojiPickerButton: View {
    @Binding var emoji: String
    @State private var isEmojiFieldFocused = false
    
    private var displayEmoji: String {
        emoji.isEmpty ? Hobby.defaultEmoji : emoji
    }
    
    var body: some View {
        VStack(spacing: Design.Spacing.sm) {
            fieldLabel("图标")
            
            ZStack {
                // Hidden emoji text field
                EmojiTextField(text: $emoji, isFirstResponder: $isEmojiFieldFocused) {
                    isEmojiFieldFocused = false
                }
                .frame(width: 72, height: 72)
                .opacity(0.01) // Nearly invisible but still tappable
                
                // Visual display
                VStack(spacing: 6) {
                    Text(displayEmoji)
                        .font(.system(size: 40))
                    
                    Text(emoji.isEmpty ? "点击选择" : "点击更换")
                        .font(Design.Fonts.label(size: 10))
                        .foregroundStyle(Design.Colors.textTertiary)
                }
                .allowsHitTesting(false)
            }
            .frame(width: 88, height: 88)
            .background(Design.Colors.card)
            .clipShape(RoundedRectangle(cornerRadius: Design.Radius.md))
            .overlay(
                RoundedRectangle(cornerRadius: Design.Radius.md)
                    .stroke(Design.Colors.cardBorder, lineWidth: 1)
            )
            .onTapGesture {
                isEmojiFieldFocused = true
            }
        }
    }
    
    private func fieldLabel(_ text: String) -> some View {
        Text(text)
            .font(Design.Fonts.label())
            .foregroundStyle(Design.Colors.textSecondary)
    }
}
