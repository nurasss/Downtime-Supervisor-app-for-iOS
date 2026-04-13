import Foundation

@MainActor
final class DashboardViewModel: ObservableObject {
    @Published var equipment: [Equipment] = []
    @Published var workOrders: [WorkOrder] = []
    @Published var spareParts: [SparePart] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    var activeWorkOrdersCount: Int {
        workOrders.filter(\.isActive).count
    }

    var criticalMaintenanceCount: Int {
        equipment.filter(\.hasCriticalMaintenance).count
    }

    var requestedPartsCount: Int {
        spareParts.filter { $0.status == .requested }.count
    }

    var recentWorkOrders: [WorkOrder] {
        Array(workOrders.prefix(3))
    }

    var maintenanceAlerts: [(Equipment, [MaintenanceTrigger])] {
        equipment.compactMap { eq in
            let triggers = eq.maintenanceTriggers
            return triggers.isEmpty ? nil : (eq, triggers)
        }
    }

    func load(
        equipmentRepo: EquipmentRepositoryProtocol,
        workOrderRepo: WorkOrderRepositoryProtocol,
        sparePartRepo: SparePartRepositoryProtocol
    ) async {
        isLoading = true
        do {
            equipment   = try await equipmentRepo.fetchAllEquipment()
            workOrders  = try await workOrderRepo.fetchAllWorkOrders()
            spareParts  = try await sparePartRepo.fetchAllParts()
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
}
