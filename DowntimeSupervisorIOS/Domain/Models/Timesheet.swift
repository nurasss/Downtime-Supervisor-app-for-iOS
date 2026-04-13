import Foundation

struct Timesheet: Identifiable, Codable, Hashable {
    let id: Int64
    let employeeId: String
    let equipmentId: String
    let workOrderId: String
    let startTime: Date
    let endTime: Date?
    let taskDescription: String
    let hoursSpent: Double
}
