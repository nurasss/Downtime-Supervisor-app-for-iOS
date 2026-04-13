import Foundation

@MainActor
final class WorkOrdersViewModel: ObservableObject {
    @Published var allWorkOrders: [WorkOrder] = []
    @Published var selectedStatus: WorkOrderStatus? = nil
    @Published var searchText = ""
    @Published var isLoading = false
    @Published var errorMessage: String?

    var filtered: [WorkOrder] {
        allWorkOrders.filter { wo in
            let matchesStatus = selectedStatus == nil || wo.status == selectedStatus
            let matchesSearch = searchText.isEmpty ||
                wo.id.localizedCaseInsensitiveContains(searchText) ||
                wo.description.localizedCaseInsensitiveContains(searchText) ||
                wo.equipmentId.localizedCaseInsensitiveContains(searchText)
            return matchesStatus && matchesSearch
        }
    }

    func load(repository: WorkOrderRepositoryProtocol) async {
        isLoading = true
        do {
            allWorkOrders = try await repository.fetchAllWorkOrders()
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
}
