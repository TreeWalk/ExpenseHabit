import SwiftUI
import UIKit

/// Haptic feedback manager for session events
enum HapticManager {
    private static let lightImpactGenerator = UIImpactFeedbackGenerator(style: .light)
    private static let mediumImpactGenerator = UIImpactFeedbackGenerator(style: .medium)
    private static let selectionGenerator = UISelectionFeedbackGenerator()
    private static let notificationGenerator = UINotificationFeedbackGenerator()
    
    /// Warm up generators to reduce first-interaction latency.
    static func warmUp() {
        lightImpactGenerator.prepare()
        mediumImpactGenerator.prepare()
        selectionGenerator.prepare()
        notificationGenerator.prepare()
    }
    
    /// Short tap for session start
    static func sessionStart() {
        lightImpactGenerator.impactOccurred()
    }
    
    /// Standard button tap feedback
    static func buttonTapped() {
        lightImpactGenerator.prepare()
        lightImpactGenerator.impactOccurred()
    }
    
    /// Selection change feedback (e.g., picking an emoji or scrolling a list)
    static func selectionChanged() {
        selectionGenerator.prepare()
        selectionGenerator.selectionChanged()
    }
    
    /// Notification feedback (success, warning, error)
    static func notification(type: UINotificationFeedbackGenerator.FeedbackType) {
        notificationGenerator.prepare()
        notificationGenerator.notificationOccurred(type)
    }
    
    /// Success notification for session end
    static func sessionEnd(crossedThreshold: Bool) {
        if crossedThreshold {
            notification(type: .success)
        } else {
            mediumImpactGenerator.prepare()
            mediumImpactGenerator.impactOccurred()
        }
    }
    
    /// Check if CPH crossed an integer threshold
    static func didCrossIntegerThreshold(from oldCPH: Double, to newCPH: Double) -> Bool {
        guard !oldCPH.isInfinite && !newCPH.isInfinite else { return false }
        return Int(oldCPH) != Int(newCPH) && newCPH < oldCPH
    }
}
