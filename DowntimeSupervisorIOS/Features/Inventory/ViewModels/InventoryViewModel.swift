import Foundation

@MainActor
final class InventoryViewModel: ObservableObject {
    @Published var allParts: [SparePart] = []
    @Published var searchText = ""
    @Published var selectedStatus: SparePartStatus? = nil
    @Published var isLoading = false
    @Published var errorMessage: String?

    var filtered: [SparePart] {
        allParts.filter { part in
            let matchesSearch = searchText.isEmpty ||
                part.name.localizedCaseInsensitiveContains(searchText) ||
                part.catalogNumber.localizedCaseInsensitiveContains(searchText)
            let matchesStatus = selectedStatus == nil || part.status == selectedStatus
            return matchesSearch && matchesStatus
        }
    }

    var criticalCount: Int {
        allParts.filter { $0.lifeSpanPlanned > 0 && $0.lifeSpanActual >= $0.lifeSpanPlanned }.count
    }

    func load(repository: SparePartRepositoryProtocol) async {
        isLoading = true
        allParts = (try? await repository.fetchAllParts()) ?? []
        isLoading = false
    }
}
