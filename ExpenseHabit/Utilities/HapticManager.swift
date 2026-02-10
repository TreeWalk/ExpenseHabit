import SwiftUI
import UIKit

/// Haptic feedback manager for session events
enum HapticManager {
    
    /// Short tap for session start
    static func sessionStart() {
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
    }
    
    /// Success notification for session end
    static func sessionEnd(crossedThreshold: Bool) {
        if crossedThreshold {
            // Long, refined "achievement" vibration
            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(.success)
        } else {
            let generator = UIImpactFeedbackGenerator(style: .medium)
            generator.impactOccurred()
        }
    }
    
    /// Check if CPH crossed an integer threshold
    static func didCrossIntegerThreshold(from oldCPH: Double, to newCPH: Double) -> Bool {
        guard !oldCPH.isInfinite && !newCPH.isInfinite else { return false }
        return Int(oldCPH) != Int(newCPH) && newCPH < oldCPH
    }
}
