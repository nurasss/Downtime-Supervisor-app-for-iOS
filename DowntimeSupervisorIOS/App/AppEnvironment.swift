import SwiftUI
import SwiftData

@MainActor
final class AppEnvironment: ObservableObject {
    let container: ModelContainer
    let authRepository: AuthRepositoryProtocol
    let equipmentRepository: EquipmentRepositoryProtocol
    let workOrderRepository: WorkOrderRepositoryProtocol
    let sparePartRepository: SparePartRepositoryProtocol

    init() {
        let schema = Schema([
            EmployeeEntity.self,
            EquipmentEntity.self,
            WorkOrderEntity.self,
            SparePartEntity.self
        ])
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        let container: ModelContainer
        do {
            container = try ModelContainer(for: schema, configurations: config)
        } catch {
            // Fallback keeps the demo app launchable if the on-disk SwiftData store fails.
            let inMemoryConfig = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
            container = try! ModelContainer(for: schema, configurations: inMemoryConfig)
        }
        self.container = container

        let context = container.mainContext
        SeedData.seedIfNeeded(context: context)

        authRepository = LocalAuthRepository(context: context)
        equipmentRepository = LocalEquipmentRepository(context: context)
        workOrderRepository = LocalWorkOrderRepository(context: context)
        sparePartRepository = LocalSparePartRepository(context: context)
    }
}
