import Foundation

struct RequestSparePartUseCase {
    let sparePartRepository: SparePartRepositoryProtocol

    func execute(
        catalogNumber: String,
        name: String,
        equipmentId: String,
        lifeSpanPlanned: Double,
        cost: Double
    ) async throws -> SparePart {
        // Rule 4: Assign next unique index for (catalogNumber, equipmentId)
        let nextIndex = try await sparePartRepository.nextUniqueIndex(
            catalogNumber: catalogNumber,
            equipmentId: equipmentId
        )

        let part = SparePart(
            id: UUID().uuidString,
            catalogNumber: catalogNumber,
            name: name,
            uniqueIndex: nextIndex,
            equipmentId: equipmentId,
            installationDate: nil,
            lifeSpanActual: 0,
            lifeSpanPlanned: lifeSpanPlanned,
            cost: cost,
            status: .requested
        )

        try await sparePartRepository.savePart(part)
        return part
    }
}
