import XCTest
@testable import DowntimeSupervisorIOS

// MARK: - In-Memory Test Repositories

final class InMemoryEquipmentRepository: EquipmentRepositoryProtocol {
    var equipment: [Equipment] = []

    func fetchAllEquipment() async throws -> [Equipment] { equipment }
    func fetchEquipment(id: String) async throws -> Equipment? { equipment.first { $0.id == id } }
    func saveEquipment(_ eq: Equipment) async throws { equipment.append(eq) }
    func updateCounters(equipmentId: String, ice: Double, drifter: Double, compressor: Double) async throws {
        guard let idx = equipment.firstIndex(where: { $0.id == equipmentId }) else {
            throw EquipmentError.notFound
        }
        let old = equipment[idx]
        equipment[idx] = Equipment(id: old.id, name: old.name, type: old.type,
                                   iceCounter: ice, drifterCounter: drifter, compressorCounter: compressor)
    }
}

final class InMemoryWorkOrderRepository: WorkOrderRepositoryProtocol {
    var workOrders: [WorkOrder] = []

    func fetchAllWorkOrders() async throws -> [WorkOrder] { workOrders }
    func fetchOpenWorkOrder(for equipmentId: String) async throws -> WorkOrder? {
        workOrders.first { $0.equipmentId == equipmentId && $0.isActive }
    }
    func saveWorkOrder(_ wo: WorkOrder) async throws { workOrders.append(wo) }
    func updateWorkOrder(_ wo: WorkOrder) async throws {
        workOrders.removeAll { $0.id == wo.id }
        workOrders.append(wo)
    }
}

final class InMemorySparePartRepository: SparePartRepositoryProtocol {
    var parts: [SparePart] = []

    func fetchParts(for equipmentId: String) async throws -> [SparePart] { parts.filter { $0.equipmentId == equipmentId } }
    func fetchAllParts() async throws -> [SparePart] { parts }
    func fetchRequestedParts() async throws -> [SparePart] { parts.filter { $0.status == .requested } }
    func savePart(_ part: SparePart) async throws { parts.append(part) }
    func updatePart(_ part: SparePart) async throws {
        parts.removeAll { $0.id == part.id }
        parts.append(part)
    }
    func nextUniqueIndex(catalogNumber: String, equipmentId: String) async throws -> Int {
        let max = parts
            .filter { $0.catalogNumber == catalogNumber && $0.equipmentId == equipmentId }
            .map(\.uniqueIndex)
            .max() ?? 0
        return max + 1
    }
}

// MARK: - Helpers

private func makeEquipment(id: String = "EQ-1", ice: Double = 100, drifter: Double = 200, compressor: Double = 500) -> Equipment {
    Equipment(id: id, name: "Test Rig", type: "Drilling Rig",
              iceCounter: ice, drifterCounter: drifter, compressorCounter: compressor)
}

private func makeOpenWorkOrder(for equipmentId: String) -> WorkOrder {
    WorkOrder(id: "WO-1", equipmentId: equipmentId, dispatcherId: "disp",
              mechanicId: nil, warehouseWorkerId: nil, status: .open,
              openingDate: Date(), closingDate: nil, description: "Test",
              currentOperatingHours: 100, failureType: nil, laborHours: 0)
}

// MARK: - Tests

final class BusinessLogicTests: XCTestCase {

    // MARK: - OpenWorkOrderUseCase

    func test_openWorkOrder_succeeds_whenNoActiveOrder() async throws {
        let eqRepo = InMemoryEquipmentRepository()
        let woRepo = InMemoryWorkOrderRepository()
        let eq = makeEquipment(ice: 100, drifter: 200, compressor: 500)
        try await eqRepo.saveEquipment(eq)

        let useCase = OpenWorkOrderUseCase(workOrderRepository: woRepo, equipmentRepository: eqRepo)
        try await useCase.execute(equipmentId: eq.id, dispatcherId: "disp",
                                  description: "Test", iceHours: 110, drifterHours: 210, compressorHours: 510)

        let orders = try await woRepo.fetchAllWorkOrders()
        XCTAssertEqual(orders.count, 1)
        XCTAssertEqual(orders.first?.status, .open)
    }

    func test_openWorkOrder_fails_whenActiveOrderAlreadyExists() async throws {
        let eqRepo = InMemoryEquipmentRepository()
        let woRepo = InMemoryWorkOrderRepository()
        let eq = makeEquipment()
        try await eqRepo.saveEquipment(eq)
        try await woRepo.saveWorkOrder(makeOpenWorkOrder(for: eq.id))

        let useCase = OpenWorkOrderUseCase(workOrderRepository: woRepo, equipmentRepository: eqRepo)
        await XCTAssertThrowsErrorAsync(
            try await useCase.execute(equipmentId: eq.id, dispatcherId: "disp",
                                      description: "Test", iceHours: 110, drifterHours: 210, compressorHours: 510)
        ) { error in
            guard case WorkOrderError.activeOrderExists = error else {
                return XCTFail("Expected activeOrderExists, got \(error)")
            }
        }
    }

    func test_openWorkOrder_fails_whenCountersDecrease_ice() async throws {
        let eqRepo = InMemoryEquipmentRepository()
        let woRepo = InMemoryWorkOrderRepository()
        let eq = makeEquipment(ice: 100, drifter: 200, compressor: 500)
        try await eqRepo.saveEquipment(eq)

        let useCase = OpenWorkOrderUseCase(workOrderRepository: woRepo, equipmentRepository: eqRepo)
        await XCTAssertThrowsErrorAsync(
            try await useCase.execute(equipmentId: eq.id, dispatcherId: "disp",
                                      description: "Test", iceHours: 90, drifterHours: 210, compressorHours: 510)
        ) { error in
            guard case WorkOrderError.countersCannotDecrease = error else {
                return XCTFail("Expected countersCannotDecrease, got \(error)")
            }
        }
    }

    func test_openWorkOrder_fails_whenCountersDecrease_drifter() async throws {
        let eqRepo = InMemoryEquipmentRepository()
        let woRepo = InMemoryWorkOrderRepository()
        let eq = makeEquipment(ice: 100, drifter: 200, compressor: 500)
        try await eqRepo.saveEquipment(eq)

        let useCase = OpenWorkOrderUseCase(workOrderRepository: woRepo, equipmentRepository: eqRepo)
        await XCTAssertThrowsErrorAsync(
            try await useCase.execute(equipmentId: eq.id, dispatcherId: "disp",
                                      description: "Test", iceHours: 110, drifterHours: 150, compressorHours: 510)
        ) { error in
            guard case WorkOrderError.countersCannotDecrease = error else {
                return XCTFail("Expected countersCannotDecrease, got \(error)")
            }
        }
    }

    func test_openWorkOrder_updatesCounters_onSuccess() async throws {
        let eqRepo = InMemoryEquipmentRepository()
        let woRepo = InMemoryWorkOrderRepository()
        let eq = makeEquipment(ice: 100, drifter: 200, compressor: 500)
        try await eqRepo.saveEquipment(eq)

        let useCase = OpenWorkOrderUseCase(workOrderRepository: woRepo, equipmentRepository: eqRepo)
        try await useCase.execute(equipmentId: eq.id, dispatcherId: "disp",
                                  description: "Test", iceHours: 150, drifterHours: 250, compressorHours: 600)

        let updated = try await eqRepo.fetchEquipment(id: eq.id)
        XCTAssertEqual(updated?.iceCounter, 150)
        XCTAssertEqual(updated?.drifterCounter, 250)
        XCTAssertEqual(updated?.compressorCounter, 600)
    }

    // MARK: - RequestSparePartUseCase

    func test_requestSparePart_assignsUniqueIndex_startingAt1() async throws {
        let repo = InMemorySparePartRepository()
        let useCase = RequestSparePartUseCase(sparePartRepository: repo)

        let part = try await useCase.execute(
            catalogNumber: "OIL-FILTER-01",
            name: "Oil Filter",
            equipmentId: "EQ-1",
            lifeSpanPlanned: 250,
            cost: 45
        )

        XCTAssertEqual(part.uniqueIndex, 1)
    }

    func test_requestSparePart_assignsSequentialUniqueIndex() async throws {
        let repo = InMemorySparePartRepository()
        let useCase = RequestSparePartUseCase(sparePartRepository: repo)

        _ = try await useCase.execute(catalogNumber: "OIL-FILTER-01", name: "Oil Filter",
                                       equipmentId: "EQ-1", lifeSpanPlanned: 250, cost: 45)
        _ = try await useCase.execute(catalogNumber: "OIL-FILTER-01", name: "Oil Filter",
                                       equipmentId: "EQ-1", lifeSpanPlanned: 250, cost: 45)
        let third = try await useCase.execute(catalogNumber: "OIL-FILTER-01", name: "Oil Filter",
                                               equipmentId: "EQ-1", lifeSpanPlanned: 250, cost: 45)

        XCTAssertEqual(third.uniqueIndex, 3)
    }

    func test_requestSparePart_indexIsIndependentPerEquipment() async throws {
        let repo = InMemorySparePartRepository()
        let useCase = RequestSparePartUseCase(sparePartRepository: repo)

        let p1 = try await useCase.execute(catalogNumber: "OIL-FILTER-01", name: "Oil Filter",
                                            equipmentId: "EQ-1", lifeSpanPlanned: 250, cost: 45)
        let p2 = try await useCase.execute(catalogNumber: "OIL-FILTER-01", name: "Oil Filter",
                                            equipmentId: "EQ-2", lifeSpanPlanned: 250, cost: 45)

        XCTAssertEqual(p1.uniqueIndex, 1)
        XCTAssertEqual(p2.uniqueIndex, 1)
    }

    func test_requestSparePart_statusIsRequested() async throws {
        let repo = InMemorySparePartRepository()
        let useCase = RequestSparePartUseCase(sparePartRepository: repo)

        let part = try await useCase.execute(catalogNumber: "SKU-01", name: "Part",
                                              equipmentId: "EQ-1", lifeSpanPlanned: 0, cost: 0)
        XCTAssertEqual(part.status, .requested)
    }

    // MARK: - IssueSparePartUseCase

    func test_issuePart_changesStatusToIssued() async throws {
        let repo = InMemorySparePartRepository()
        let part = SparePart(id: "SP-1", catalogNumber: "SKU-01", name: "Filter",
                             uniqueIndex: 1, equipmentId: "EQ-1", installationDate: nil,
                             lifeSpanActual: 0, lifeSpanPlanned: 250, cost: 45, status: .requested)
        try await repo.savePart(part)

        let useCase = IssueSparePartUseCase(sparePartRepository: repo)
        try await useCase.execute(part: part)

        let issued = try await repo.fetchAllParts().first { $0.id == "SP-1" }
        XCTAssertEqual(issued?.status, .issued)
    }

    // MARK: - CheckMaintenanceTriggersUseCase

    func test_maintenanceTriggers_allThresholdsMet() {
        let eq = Equipment(id: "EQ-1", name: "Rig", type: "Drill",
                           iceCounter: 250, drifterCounter: 400, compressorCounter: 1000)
        let useCase = CheckMaintenanceTriggersUseCase()
        let triggers = useCase.execute(equipment: eq)

        XCTAssertTrue(triggers.contains(.iceService))
        XCTAssertTrue(triggers.contains(.drifterCheck))
        XCTAssertTrue(triggers.contains(.compressorOverhaul))
    }

    func test_maintenanceTriggers_belowThresholds_returnsEmpty() {
        let eq = Equipment(id: "EQ-1", name: "Rig", type: "Drill",
                           iceCounter: 249, drifterCounter: 399, compressorCounter: 999)
        let useCase = CheckMaintenanceTriggersUseCase()
        let triggers = useCase.execute(equipment: eq)
        XCTAssertTrue(triggers.isEmpty)
    }

    func test_maintenanceTriggers_iceOnly() {
        let eq = Equipment(id: "EQ-1", name: "Rig", type: "Drill",
                           iceCounter: 250, drifterCounter: 100, compressorCounter: 100)
        let triggers = CheckMaintenanceTriggersUseCase().execute(equipment: eq)
        XCTAssertEqual(triggers, [.iceService])
    }

    // MARK: - Analytics Calculations

    func test_calculateMTBF_withFailures() {
        let result = ReliabilityAnalytics.calculateMTBF(uptime: 1000, failureCount: 5)
        XCTAssertEqual(result, 200.0, accuracy: 0.01)
    }

    func test_calculateMTBF_noFailures_returnsUptime() {
        let result = ReliabilityAnalytics.calculateMTBF(uptime: 500, failureCount: 0)
        XCTAssertEqual(result, 500.0, accuracy: 0.01)
    }

    func test_calculateMTTR() {
        let result = ReliabilityAnalytics.calculateMTTR(totalRepairHours: 20, repairCount: 4)
        XCTAssertEqual(result, 5.0, accuracy: 0.01)
    }

    func test_calculateKTG() {
        let result = ReliabilityAnalytics.calculateKTG(mtbf: 100, mttr: 20)
        XCTAssertEqual(result, 100.0 / 120.0, accuracy: 0.001)
    }

    func test_calculateKTG_zeroDenominator_returnsZero() {
        let result = ReliabilityAnalytics.calculateKTG(mtbf: 0, mttr: 0)
        XCTAssertEqual(result, 0)
    }

    func test_calculateTCO() {
        let parts = [
            SparePart(id: "1", catalogNumber: "A", name: "P1", uniqueIndex: 1,
                      equipmentId: "E1", installationDate: nil, lifeSpanActual: 0,
                      lifeSpanPlanned: 0, cost: 100, status: .requested),
            SparePart(id: "2", catalogNumber: "B", name: "P2", uniqueIndex: 1,
                      equipmentId: "E1", installationDate: nil, lifeSpanActual: 0,
                      lifeSpanPlanned: 0, cost: 250, status: .issued)
        ]
        let tco = ReliabilityAnalytics.calculateTCO(spareParts: parts, laborCost: 500)
        XCTAssertEqual(tco, 850.0, accuracy: 0.01)
    }
}

// MARK: - Async Throws Helper

func XCTAssertThrowsErrorAsync<T>(
    _ expression: @autoclosure () async throws -> T,
    _ message: String = "",
    file: StaticString = #filePath,
    line: UInt = #line,
    _ errorHandler: (_ error: Error) -> Void = { _ in }
) async {
    do {
        _ = try await expression()
        XCTFail("Expected error but got success. \(message)", file: file, line: line)
    } catch {
        errorHandler(error)
    }
}
