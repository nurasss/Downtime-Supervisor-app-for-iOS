import SwiftData
import Foundation

@MainActor
final class LocalEquipmentRepository: EquipmentRepositoryProtocol {
    private let context: ModelContext

    init(context: ModelContext) { self.context = context }

    func fetchAllEquipment() async throws -> [Equipment] {
        let descriptor = FetchDescriptor<EquipmentEntity>(sortBy: [SortDescriptor(\.name)])
        let entities = try context.fetch(descriptor)
        return entities.map(EquipmentMapper.toDomain)
    }

    func fetchEquipment(id: String) async throws -> Equipment? {
        let descriptor = FetchDescriptor<EquipmentEntity>(
            predicate: #Predicate { $0.id == id }
        )
        return try context.fetch(descriptor).first.map(EquipmentMapper.toDomain)
    }

    func saveEquipment(_ equipment: Equipment) async throws {
        let entity = EquipmentMapper.toEntity(equipment)
        context.insert(entity)
        try context.save()
    }

    func updateCounters(equipmentId: String, ice: Double, drifter: Double, compressor: Double) async throws {
        let descriptor = FetchDescriptor<EquipmentEntity>(
            predicate: #Predicate { $0.id == equipmentId }
        )
        guard let entity = try context.fetch(descriptor).first else {
            throw EquipmentError.notFound
        }
        entity.iceCounter = ice
        entity.drifterCounter = drifter
        entity.compressorCounter = compressor
        try context.save()
    }
}
