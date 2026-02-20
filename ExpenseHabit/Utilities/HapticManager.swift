import SwiftUI
import UIKit

/// Haptic feedback manager for session events
enum HapticManager {
    
    /// Short tap for session start
    static func sessionStart() {
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
    }
    
    /// Standard button tap feedback
    static func buttonTapped() {
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.prepare()
        generator.impactOccurred()
    }
    
    /// Selection change feedback (e.g., picking an emoji or scrolling a list)
    static func selectionChanged() {
        let generator = UISelectionFeedbackGenerator()
        generator.prepare()
        generator.selectionChanged()
    }
    
    /// Notification feedback (success, warning, error)
    static func notification(type: UINotificationFeedbackGenerator.FeedbackType) {
        let generator = UINotificationFeedbackGenerator()
        generator.prepare()
        generator.notificationOccurred(type)
    }
    
    /// Success notification for session end
    static func sessionEnd(crossedThreshold: Bool) {
        if crossedThreshold {
            notification(type: .success)
        } else {
            let generator = UIImpactFeedbackGenerator(style: .medium)
            generator.prepare()
            generator.impactOccurred()
        }
    }
    
    /// Check if CPH crossed an integer threshold
    static func didCrossIntegerThreshold(from oldCPH: Double, to newCPH: Double) -> Bool {
        guard !oldCPH.isInfinite && !newCPH.isInfinite else { return false }
        return Int(oldCPH) != Int(newCPH) && newCPH < oldCPH
    }
}
