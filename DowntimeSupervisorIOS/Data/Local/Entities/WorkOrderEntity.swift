import SwiftData
import Foundation

@Model
final class WorkOrderEntity {
    @Attribute(.unique) var id: String
    var equipmentId: String
    var dispatcherId: String
    var mechanicId: String?
    var warehouseWorkerId: String?
    var status: String
    var openingDate: Date
    var closingDate: Date?
    var descriptionText: String
    var currentOperatingHours: Double
    var failureType: String?
    var laborHours: Double

    init(id: String, equipmentId: String, dispatcherId: String,
         mechanicId: String? = nil, warehouseWorkerId: String? = nil,
         status: String, openingDate: Date = Date(), closingDate: Date? = nil,
         descriptionText: String, currentOperatingHours: Double,
         failureType: String? = nil, laborHours: Double = 0) {
        self.id = id
        self.equipmentId = equipmentId
        self.dispatcherId = dispatcherId
        self.mechanicId = mechanicId
        self.warehouseWorkerId = warehouseWorkerId
        self.status = status
        self.openingDate = openingDate
        self.closingDate = closingDate
        self.descriptionText = descriptionText
        self.currentOperatingHours = currentOperatingHours
        self.failureType = failureType
        self.laborHours = laborHours
    }
}
