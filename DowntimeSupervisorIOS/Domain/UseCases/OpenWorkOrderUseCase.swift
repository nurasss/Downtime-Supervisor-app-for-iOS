import Foundation

struct OpenWorkOrderUseCase {
    let workOrderRepository: WorkOrderRepositoryProtocol
    let equipmentRepository: EquipmentRepositoryProtocol

    func execute(
        equipmentId: String,
        dispatcherId: String,
        description: String,
        iceHours: Double,
        drifterHours: Double,
        compressorHours: Double
    ) async throws {
        // Rule 1: No duplicate active work order
        if let existing = try await workOrderRepository.fetchOpenWorkOrder(for: equipmentId) {
            throw WorkOrderError.activeOrderExists(existing.id)
        }

        // Rule 2 & 3: Counters cannot decrease + fetch equipment
        guard let equipment = try await equipmentRepository.fetchEquipment(id: equipmentId) else {
            throw WorkOrderError.equipmentNotFound
        }

        if iceHours < equipment.iceCounter
            || drifterHours < equipment.drifterCounter
            || compressorHours < equipment.compressorCounter {
            throw WorkOrderError.countersCannotDecrease
        }

        // Create work order
        let newWO = WorkOrder(
            id: "WO-\(UUID().uuidString.prefix(8).uppercased())",
            equipmentId: equipmentId,
            dispatcherId: dispatcherId,
            mechanicId: nil,
            warehouseWorkerId: nil,
            status: .open,
            openingDate: Date(),
            closingDate: nil,
            description: description,
            currentOperatingHours: iceHours,
            failureType: nil,
            laborHours: 0
        )

        try await workOrderRepository.saveWorkOrder(newWO)

        // Rule 3: Update all counters together
        try await equipmentRepository.updateCounters(
            equipmentId: equipmentId,
            ice: iceHours,
            drifter: drifterHours,
            compressor: compressorHours
        )
    }
}
