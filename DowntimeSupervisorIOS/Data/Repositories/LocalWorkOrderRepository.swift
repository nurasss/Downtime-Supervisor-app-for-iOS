import SwiftData
import Foundation

@MainActor
final class LocalWorkOrderRepository: WorkOrderRepositoryProtocol {
    private let context: ModelContext

    init(context: ModelContext) { self.context = context }

    func fetchAllWorkOrders() async throws -> [WorkOrder] {
        var descriptor = FetchDescriptor<WorkOrderEntity>(
            sortBy: [SortDescriptor(\.openingDate, order: .reverse)]
        )
        descriptor.fetchLimit = 200
        let entities = try context.fetch(descriptor)
        return entities.map(WorkOrderMapper.toDomain)
    }

    func fetchOpenWorkOrder(for equipmentId: String) async throws -> WorkOrder? {
        let activeStatuses = ["OPEN", "IN_PROGRESS", "WAITING_FOR_PARTS"]
        let descriptor = FetchDescriptor<WorkOrderEntity>(
            predicate: #Predicate { entity in
                entity.equipmentId == equipmentId &&
                (entity.status == "OPEN" ||
                 entity.status == "IN_PROGRESS" ||
                 entity.status == "WAITING_FOR_PARTS")
            }
        )
        _ = activeStatuses // suppress warning
        return try context.fetch(descriptor).first.map(WorkOrderMapper.toDomain)
    }

    func saveWorkOrder(_ workOrder: WorkOrder) async throws {
        let entity = WorkOrderMapper.toEntity(workOrder)
        context.insert(entity)
        try context.save()
    }

    func updateWorkOrder(_ workOrder: WorkOrder) async throws {
        let id = workOrder.id
        let descriptor = FetchDescriptor<WorkOrderEntity>(
            predicate: #Predicate { $0.id == id }
        )
        guard let entity = try context.fetch(descriptor).first else { return }
        entity.status = workOrder.status.rawValue
        entity.mechanicId = workOrder.mechanicId
        entity.warehouseWorkerId = workOrder.warehouseWorkerId
        entity.closingDate = workOrder.closingDate
        entity.laborHours = workOrder.laborHours
        entity.failureType = workOrder.failureType
        try context.save()
    }
}
