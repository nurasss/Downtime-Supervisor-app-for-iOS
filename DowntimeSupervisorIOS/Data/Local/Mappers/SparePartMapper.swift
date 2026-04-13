import Foundation

enum SparePartMapper {
    static func toDomain(_ entity: SparePartEntity) -> SparePart {
        SparePart(
            id: entity.id,
            catalogNumber: entity.catalogNumber,
            name: entity.name,
            uniqueIndex: entity.uniqueIndex,
            equipmentId: entity.equipmentId,
            installationDate: entity.installationDate,
            lifeSpanActual: entity.lifeSpanActual,
            lifeSpanPlanned: entity.lifeSpanPlanned,
            cost: entity.cost,
            status: SparePartStatus(rawValue: entity.status) ?? .requested
        )
    }

    static func toEntity(_ domain: SparePart) -> SparePartEntity {
        SparePartEntity(
            id: domain.id,
            catalogNumber: domain.catalogNumber,
            name: domain.name,
            uniqueIndex: domain.uniqueIndex,
            equipmentId: domain.equipmentId,
            installationDate: domain.installationDate,
            lifeSpanActual: domain.lifeSpanActual,
            lifeSpanPlanned: domain.lifeSpanPlanned,
            cost: domain.cost,
            status: domain.status.rawValue
        )
    }
}
