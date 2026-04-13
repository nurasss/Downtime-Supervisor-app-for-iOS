import Foundation

@MainActor
final class EquipmentListViewModel: ObservableObject {
    @Published var allEquipment: [Equipment] = []
    @Published var searchText = ""
    @Published var selectedType: String? = nil
    @Published var isLoading = false
    @Published var errorMessage: String?

    var availableTypes: [String] {
        Array(Set(allEquipment.map(\.type))).sorted()
    }

    var filtered: [Equipment] {
        allEquipment.filter { eq in
            let matchesSearch = searchText.isEmpty ||
                eq.name.localizedCaseInsensitiveContains(searchText) ||
                eq.type.localizedCaseInsensitiveContains(searchText)
            let matchesType = selectedType == nil || eq.type == selectedType
            return matchesSearch && matchesType
        }
    }

    func load(repository: EquipmentRepositoryProtocol) async {
        isLoading = true
        do {
            allEquipment = try await repository.fetchAllEquipment()
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
}
