import Foundation

@MainActor
final class EquipmentDetailViewModel: ObservableObject {
    @Published var equipment: Equipment
    @Published var activeWorkOrder: WorkOrder?
    @Published var spareParts: [SparePart] = []
    @Published var isLoading = false

    init(equipment: Equipment) {
        self.equipment = equipment
    }

    func load(
        workOrderRepo: WorkOrderRepositoryProtocol,
        sparePartRepo: SparePartRepositoryProtocol
    ) async {
        isLoading = true
        activeWorkOrder = try? await workOrderRepo.fetchOpenWorkOrder(for: equipment.id)
        spareParts      = (try? await sparePartRepo.fetchParts(for: equipment.id)) ?? []
        isLoading = false
    }
}
