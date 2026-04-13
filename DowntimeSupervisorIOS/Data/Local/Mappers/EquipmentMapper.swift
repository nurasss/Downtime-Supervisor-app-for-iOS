import Foundation

enum EquipmentMapper {
    static func toDomain(_ entity: EquipmentEntity) -> Equipment {
        Equipment(
            id: entity.id,
            name: entity.name,
            type: entity.type,
            iceCounter: entity.iceCounter,
            drifterCounter: entity.drifterCounter,
            compressorCounter: entity.compressorCounter
        )
    }

    static func toEntity(_ domain: Equipment) -> EquipmentEntity {
        EquipmentEntity(
            id: domain.id,
            name: domain.name,
            type: domain.type,
            iceCounter: domain.iceCounter,
            drifterCounter: domain.drifterCounter,
            compressorCounter: domain.compressorCounter
        )
    }
}
