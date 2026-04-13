import SwiftData
import Foundation

@Model
final class EquipmentEntity {
    @Attribute(.unique) var id: String
    var name: String
    var type: String
    var iceCounter: Double
    var drifterCounter: Double
    var compressorCounter: Double

    init(id: String, name: String, type: String,
         iceCounter: Double = 0, drifterCounter: Double = 0, compressorCounter: Double = 0) {
        self.id = id
        self.name = name
        self.type = type
        self.iceCounter = iceCounter
        self.drifterCounter = drifterCounter
        self.compressorCounter = compressorCounter
    }
}
