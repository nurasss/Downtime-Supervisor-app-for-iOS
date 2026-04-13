import SwiftData
import Foundation

@MainActor
final class LocalSparePartRepository: SparePartRepositoryProtocol {
    private let context: ModelContext

    init(context: ModelContext) { self.context = context }

    func fetchParts(for equipmentId: String) async throws -> [SparePart] {
        let descriptor = FetchDescriptor<SparePartEntity>(
            predicate: #Predicate { $0.equipmentId == equipmentId },
            sortBy: [SortDescriptor(\.uniqueIndex)]
        )
        return try context.fetch(descriptor).map(SparePartMapper.toDomain)
    }

    func fetchAllParts() async throws -> [SparePart] {
        let descriptor = FetchDescriptor<SparePartEntity>(
            sortBy: [SortDescriptor(\.name)]
        )
        return try context.fetch(descriptor).map(SparePartMapper.toDomain)
    }

    func fetchRequestedParts() async throws -> [SparePart] {
        let descriptor = FetchDescriptor<SparePartEntity>(
            predicate: #Predicate { $0.status == "REQUESTED" },
            sortBy: [SortDescriptor(\.name)]
        )
        return try context.fetch(descriptor).map(SparePartMapper.toDomain)
    }

    func savePart(_ part: SparePart) async throws {
        let entity = SparePartMapper.toEntity(part)
        context.insert(entity)
        try context.save()
    }

    func updatePart(_ part: SparePart) async throws {
        let id = part.id
        let descriptor = FetchDescriptor<SparePartEntity>(
            predicate: #Predicate { $0.id == id }
        )
        guard let entity = try context.fetch(descriptor).first else { return }
        entity.status = part.status.rawValue
        entity.lifeSpanActual = part.lifeSpanActual
        entity.installationDate = part.installationDate
        try context.save()
    }

    func nextUniqueIndex(catalogNumber: String, equipmentId: String) async throws -> Int {
        let descriptor = FetchDescriptor<SparePartEntity>(
            predicate: #Predicate {
                $0.catalogNumber == catalogNumber && $0.equipmentId == equipmentId
            }
        )
        let existing = try context.fetch(descriptor)
        let maxIndex = existing.map(\.uniqueIndex).max() ?? 0
        return maxIndex + 1
    }
}
