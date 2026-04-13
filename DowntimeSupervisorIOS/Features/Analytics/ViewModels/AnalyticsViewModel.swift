import Foundation

@MainActor
final class AnalyticsViewModel: ObservableObject {
    @Published var result: AnalyticsResult?
    @Published var workOrders: [WorkOrder] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    var failureCount: Int { workOrders.filter { !$0.isActive }.count }
    var openCount: Int    { workOrders.filter(\.isActive).count }

    var downtimeByStatus: [(String, Int)] {
        WorkOrderStatus.allCases.compactMap { status in
            let count = workOrders.filter { $0.status == status }.count
            return count > 0 ? (status.displayName, count) : nil
        }
    }

    func load(
        workOrderRepo: WorkOrderRepositoryProtocol,
        sparePartRepo: SparePartRepositoryProtocol
    ) async {
        isLoading = true
        do {
            let fetchedWO = try await workOrderRepo.fetchAllWorkOrders()
            let fetchedSP = try await sparePartRepo.fetchAllParts()
            workOrders = fetchedWO
            result = CalculateAnalyticsUseCase().execute(workOrders: fetchedWO, spareParts: fetchedSP)
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
}
