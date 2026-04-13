import Foundation

@MainActor
final class MechanicViewModel: ObservableObject {
    @Published var activeWorkOrders: [WorkOrder] = []
    @Published var allEquipment: [Equipment] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var successMessage: String?

    // Spare Part Request form
    @Published var requestEquipmentId = ""
    @Published var requestCatalogNumber = ""
    @Published var requestPartName = ""
    @Published var requestLifeSpanText = ""
    @Published var requestCostText = ""
    @Published var isSubmittingRequest = false
    @Published var showRequestSheet = false

    var requestLifeSpan: Double { Double(requestLifeSpanText) ?? 0 }
    var requestCost: Double { Double(requestCostText) ?? 0 }

    var requestFormValid: Bool {
        !requestEquipmentId.isEmpty &&
        !requestCatalogNumber.trimmingCharacters(in: .whitespaces).isEmpty &&
        !requestPartName.trimmingCharacters(in: .whitespaces).isEmpty
    }

    func load(
        workOrderRepo: WorkOrderRepositoryProtocol,
        equipmentRepo: EquipmentRepositoryProtocol
    ) async {
        isLoading = true
        let all      = (try? await workOrderRepo.fetchAllWorkOrders()) ?? []
        activeWorkOrders = all.filter(\.isActive)
        allEquipment = (try? await equipmentRepo.fetchAllEquipment()) ?? []
        isLoading = false
    }

    func submitPartRequest(repository: SparePartRepositoryProtocol) async {
        guard requestFormValid else {
            errorMessage = "Заполните все обязательные поля."
            return
        }
        isSubmittingRequest = true
        errorMessage = nil
        let useCase = RequestSparePartUseCase(sparePartRepository: repository)
        do {
            let part = try await useCase.execute(
                catalogNumber: requestCatalogNumber.trimmingCharacters(in: .whitespaces),
                name: requestPartName.trimmingCharacters(in: .whitespaces),
                equipmentId: requestEquipmentId,
                lifeSpanPlanned: requestLifeSpan,
                cost: requestCost
            )
            successMessage = "Деталь «\(part.displayName)» успешно запрошена."
            resetRequestForm()
            showRequestSheet = false
        } catch {
            errorMessage = error.localizedDescription
        }
        isSubmittingRequest = false
    }

    private func resetRequestForm() {
        requestEquipmentId = ""
        requestCatalogNumber = ""
        requestPartName = ""
        requestLifeSpanText = ""
        requestCostText = ""
    }
}
