import Foundation
import SwiftData

@Model
final class SoftAsset {
    var title: String
    var duration: TimeInterval // Seconds
    var date: Date
    
    var hobby: Hobby?
    
    init(title: String, duration: TimeInterval, date: Date = Date()) {
        self.title = title
        self.duration = duration
        self.date = date
    }
    
    var durationFormatted: String {
        let totalSeconds = Int(duration)
        let h = totalSeconds / 3600
        let m = (totalSeconds % 3600) / 60
        if h > 0 {
            return String(format: "%dh %02dm", h, m)
        }
        return String(format: "%dm", m)
    }
}
