import Foundation

@MainActor
final class WarehouseViewModel: ObservableObject {
    @Published var requestedParts: [SparePart] = []
    @Published var searchText = ""
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var successMessage: String?

    var filtered: [SparePart] {
        guard !searchText.isEmpty else { return requestedParts }
        return requestedParts.filter {
            $0.name.localizedCaseInsensitiveContains(searchText) ||
            $0.catalogNumber.localizedCaseInsensitiveContains(searchText) ||
            $0.equipmentId.localizedCaseInsensitiveContains(searchText)
        }
    }

    func load(repository: SparePartRepositoryProtocol) async {
        isLoading = true
        requestedParts = (try? await repository.fetchRequestedParts()) ?? []
        isLoading = false
    }

    func issuePart(_ part: SparePart, repository: SparePartRepositoryProtocol) async {
        let useCase = IssueSparePartUseCase(sparePartRepository: repository)
        do {
            try await useCase.execute(part: part)
            requestedParts.removeAll { $0.id == part.id }
            successMessage = "Деталь «\(part.displayName)» выдана."
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
