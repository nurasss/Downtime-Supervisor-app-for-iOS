import Foundation

enum WorkOrderMapper {
    static func toDomain(_ entity: WorkOrderEntity) -> WorkOrder {
        WorkOrder(
            id: entity.id,
            equipmentId: entity.equipmentId,
            dispatcherId: entity.dispatcherId,
            mechanicId: entity.mechanicId,
            warehouseWorkerId: entity.warehouseWorkerId,
            status: WorkOrderStatus(rawValue: entity.status) ?? .open,
            openingDate: entity.openingDate,
            closingDate: entity.closingDate,
            description: entity.descriptionText,
            currentOperatingHours: entity.currentOperatingHours,
            failureType: entity.failureType,
            laborHours: entity.laborHours
        )
    }

    static func toEntity(_ domain: WorkOrder) -> WorkOrderEntity {
        WorkOrderEntity(
            id: domain.id,
            equipmentId: domain.equipmentId,
            dispatcherId: domain.dispatcherId,
            mechanicId: domain.mechanicId,
            warehouseWorkerId: domain.warehouseWorkerId,
            status: domain.status.rawValue,
            openingDate: domain.openingDate,
            closingDate: domain.closingDate,
            descriptionText: domain.description,
            currentOperatingHours: domain.currentOperatingHours,
            failureType: domain.failureType,
            laborHours: domain.laborHours
        )
    }
}
