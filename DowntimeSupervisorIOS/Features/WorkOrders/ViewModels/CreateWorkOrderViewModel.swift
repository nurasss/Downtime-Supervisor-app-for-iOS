import Foundation

@MainActor
final class CreateWorkOrderViewModel: ObservableObject {
    // Form fields
    @Published var selectedEquipmentId: String = ""
    @Published var description: String = ""
    @Published var iceHoursText: String = ""
    @Published var drifterHoursText: String = ""
    @Published var compressorHoursText: String = ""

    // State
    @Published var allEquipment: [Equipment] = []
    @Published var isLoading = false
    @Published var isSaving = false
    @Published var errorMessage: String?
    @Published var didSaveSuccessfully = false

    var iceHours: Double { Double(iceHoursText) ?? -1 }
    var drifterHours: Double { Double(drifterHoursText) ?? -1 }
    var compressorHours: Double { Double(compressorHoursText) ?? -1 }

    var selectedEquipment: Equipment? {
        allEquipment.first { $0.id == selectedEquipmentId }
    }

    var isFormValid: Bool {
        !selectedEquipmentId.isEmpty &&
        !description.trimmingCharacters(in: .whitespaces).isEmpty &&
        iceHours >= 0 &&
        drifterHours >= 0 &&
        compressorHours >= 0
    }

    // Optional pre-selection from EquipmentDetailView
    func preselect(_ equipment: Equipment) {
        selectedEquipmentId = equipment.id
        iceHoursText = String(format: "%.0f", equipment.iceCounter)
        drifterHoursText = String(format: "%.0f", equipment.drifterCounter)
        compressorHoursText = String(format: "%.0f", equipment.compressorCounter)
    }

    func loadEquipment(repository: EquipmentRepositoryProtocol) async {
        isLoading = true
        allEquipment = (try? await repository.fetchAllEquipment()) ?? []
        isLoading = false
    }

    func submit(
        dispatcherId: String,
        equipmentRepo: EquipmentRepositoryProtocol,
        workOrderRepo: WorkOrderRepositoryProtocol
    ) async {
        guard isFormValid else {
            errorMessage = "Заполните все обязательные поля."
            return
        }
        isSaving = true
        errorMessage = nil
        let useCase = OpenWorkOrderUseCase(
            workOrderRepository: workOrderRepo,
            equipmentRepository: equipmentRepo
        )
        do {
            try await useCase.execute(
                equipmentId: selectedEquipmentId,
                dispatcherId: dispatcherId,
                description: description.trimmingCharacters(in: .whitespaces),
                iceHours: iceHours,
                drifterHours: drifterHours,
                compressorHours: compressorHours
            )
            didSaveSuccessfully = true
        } catch {
            errorMessage = error.localizedDescription
        }
        isSaving = false
    }
}
