import Foundation
import SwiftData

@Model
final class HardAsset {
    var name: String
    var cost: Double
    var purchaseDate: Date
    
    var hobby: Hobby?
    
    init(name: String, cost: Double, purchaseDate: Date = Date()) {
        self.name = name
        self.cost = cost
        self.purchaseDate = purchaseDate
    }
}
