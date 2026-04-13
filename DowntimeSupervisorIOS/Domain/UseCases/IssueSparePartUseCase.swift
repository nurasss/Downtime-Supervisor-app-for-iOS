import Foundation

struct IssueSparePartUseCase {
    let sparePartRepository: SparePartRepositoryProtocol

    func execute(part: SparePart) async throws {
        let updated = SparePart(
            id: part.id,
            catalogNumber: part.catalogNumber,
            name: part.name,
            uniqueIndex: part.uniqueIndex,
            equipmentId: part.equipmentId,
            installationDate: part.installationDate,
            lifeSpanActual: part.lifeSpanActual,
            lifeSpanPlanned: part.lifeSpanPlanned,
            cost: part.cost,
            status: .issued
        )
        try await sparePartRepository.updatePart(updated)
    }
}
