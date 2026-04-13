import Foundation

struct WorkOrder: Identifiable, Codable, Hashable {
    let id: String           // maps to Android's woNumber
    let equipmentId: String
    let dispatcherId: String
    let mechanicId: String?
    let warehouseWorkerId: String?
    let status: WorkOrderStatus
    let openingDate: Date
    let closingDate: Date?
    let description: String
    let currentOperatingHours: Double
    let failureType: String?
    let laborHours: Double

    var isActive: Bool { status.isActive }
}
