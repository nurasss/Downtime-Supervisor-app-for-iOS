import Foundation

protocol WorkOrderRepositoryProtocol {
    func fetchAllWorkOrders() async throws -> [WorkOrder]
    func fetchOpenWorkOrder(for equipmentId: String) async throws -> WorkOrder?
    func saveWorkOrder(_ workOrder: WorkOrder) async throws
    func updateWorkOrder(_ workOrder: WorkOrder) async throws
}

enum WorkOrderError: LocalizedError {
    case activeOrderExists(String)
    case equipmentNotFound
    case countersCannotDecrease

    var errorDescription: String? {
        switch self {
        case .activeOrderExists(let id):
            return "Для этого оборудования уже есть активная заявка \(id)."
        case .equipmentNotFound:
            return "Оборудование не найдено."
        case .countersCannotDecrease:
            return "Новые показания счётчиков не могут быть ниже предыдущих."
        }
    }
}
