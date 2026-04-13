import Foundation

struct CheckMaintenanceTriggersUseCase {
    func execute(equipment: Equipment) -> [MaintenanceTrigger] {
        equipment.maintenanceTriggers
    }
}
