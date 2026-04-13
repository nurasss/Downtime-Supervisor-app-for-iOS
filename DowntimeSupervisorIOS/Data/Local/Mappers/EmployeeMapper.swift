import Foundation

enum EmployeeMapper {
    static func toDomain(_ entity: EmployeeEntity) -> Employee {
        Employee(
            id: entity.id,
            fullName: entity.fullName,
            role: UserRole(rawValue: entity.role) ?? .dispatcher,
            skillLevel: entity.skillLevel
        )
    }

    static func toEntity(_ domain: Employee) -> EmployeeEntity {
        EmployeeEntity(
            id: domain.id,
            fullName: domain.fullName,
            role: domain.role.rawValue,
            skillLevel: domain.skillLevel
        )
    }
}
