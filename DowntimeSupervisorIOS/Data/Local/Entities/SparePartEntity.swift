import SwiftData
import Foundation

@Model
final class SparePartEntity {
    @Attribute(.unique) var id: String
    var catalogNumber: String
    var name: String
    var uniqueIndex: Int
    var equipmentId: String
    var installationDate: Date?
    var lifeSpanActual: Double
    var lifeSpanPlanned: Double
    var cost: Double
    var status: String

    init(id: String, catalogNumber: String, name: String, uniqueIndex: Int,
         equipmentId: String, installationDate: Date? = nil,
         lifeSpanActual: Double = 0, lifeSpanPlanned: Double = 0,
         cost: Double = 0, status: String = "REQUESTED") {
        self.id = id
        self.catalogNumber = catalogNumber
        self.name = name
        self.uniqueIndex = uniqueIndex
        self.equipmentId = equipmentId
        self.installationDate = installationDate
        self.lifeSpanActual = lifeSpanActual
        self.lifeSpanPlanned = lifeSpanPlanned
        self.cost = cost
        self.status = status
    }
}
