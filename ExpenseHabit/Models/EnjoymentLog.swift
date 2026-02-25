import Foundation
import SwiftData

@Model
final class EnjoymentLog {
    var date: Date
    var score: Int // 1-10
    var note: String? // Optional reason for change
    
    @Relationship(inverse: \Hobby.enjoymentHistory)
    var skill: Hobby?
    
    init(date: Date = Date(), score: Int, note: String? = nil) {
        self.date = date
        self.score = min(max(score, 1), 10)
        self.note = note
    }
}
