import SwiftData
import Foundation

enum SeedData {
    private static let seededKey = "ds_seeded_v1"

    static func seedIfNeeded(context: ModelContext) {
        guard !UserDefaults.standard.bool(forKey: seededKey) else { return }
        seedEmployees(context: context)
        seedEquipment(context: context)
        seedWorkOrders(context: context)
        seedSpareParts(context: context)
        try? context.save()
        UserDefaults.standard.set(true, forKey: seededKey)
    }

    // MARK: - Сотрудники (демо-пользователи)

    private static func seedEmployees(context: ModelContext) {
        let employees: [EmployeeEntity] = [
            EmployeeEntity(id: "dispatch",  fullName: "Алексей Диспетчеров", role: "Dispatcher",      skillLevel: 3),
            EmployeeEntity(id: "mechanic",  fullName: "Борис Механиков",     role: "Mechanic",         skillLevel: 4),
            EmployeeEntity(id: "warehouse", fullName: "Клара Складова",      role: "Warehouse Worker", skillLevel: 2),
            EmployeeEntity(id: "admin",     fullName: "Диана Администратор", role: "Admin",            skillLevel: 5)
        ]
        employees.forEach { context.insert($0) }
    }

    // MARK: - Техника

    private static func seedEquipment(context: ModelContext) {
        let items: [EquipmentEntity] = [
            EquipmentEntity(id: "EQ-001", name: "Atlas Copco D65",  type: "Буровая установка",
                            iceCounter: 230, drifterCounter: 385, compressorCounter: 950),
            EquipmentEntity(id: "EQ-002", name: "Sandvik DT922i",   type: "Буровая установка",
                            iceCounter: 120, drifterCounter: 200, compressorCounter: 450),
            EquipmentEntity(id: "EQ-003", name: "Caterpillar 336",  type: "Экскаватор",
                            iceCounter: 80,  drifterCounter: 150, compressorCounter: 300),
            EquipmentEntity(id: "EQ-004", name: "Komatsu PC210",    type: "Экскаватор",
                            iceCounter: 260, drifterCounter: 410, compressorCounter: 1020),
            EquipmentEntity(id: "EQ-005", name: "Volvo L120H",      type: "Колёсный погрузчик",
                            iceCounter: 50,  drifterCounter: 90,  compressorCounter: 200)
        ]
        items.forEach { context.insert($0) }
    }

    // MARK: - Заявки на ремонт

    private static func seedWorkOrders(context: ModelContext) {
        let calendar = Calendar.current
        let now = Date()

        let orders: [WorkOrderEntity] = [
            WorkOrderEntity(
                id: "WO-ALPHA01", equipmentId: "EQ-001", dispatcherId: "dispatch",
                mechanicId: "mechanic", status: "IN_PROGRESS",
                openingDate: calendar.date(byAdding: .day, value: -3, to: now)!,
                descriptionText: "Перегрев двигателя ДВС при высоких оборотах",
                currentOperatingHours: 230, failureType: "Механический", laborHours: 5
            ),
            WorkOrderEntity(
                id: "WO-BETA02", equipmentId: "EQ-002", dispatcherId: "dispatch",
                status: "OPEN",
                openingDate: calendar.date(byAdding: .day, value: -1, to: now)!,
                descriptionText: "Утечка гидравлики дрифтера",
                currentOperatingHours: 200, failureType: "Механический", laborHours: 0
            ),
            WorkOrderEntity(
                id: "WO-GAMMA03", equipmentId: "EQ-003", dispatcherId: "dispatch",
                mechanicId: "mechanic", warehouseWorkerId: "warehouse",
                status: "WAITING_FOR_PARTS",
                openingDate: calendar.date(byAdding: .day, value: -7, to: now)!,
                descriptionText: "Требуется замена цилиндра стрелы",
                currentOperatingHours: 80, failureType: "Механический", laborHours: 8
            ),
            WorkOrderEntity(
                id: "WO-DELTA04", equipmentId: "EQ-004", dispatcherId: "dispatch",
                mechanicId: "mechanic", status: "COMPLETED",
                openingDate: calendar.date(byAdding: .day, value: -14, to: now)!,
                closingDate: calendar.date(byAdding: .day, value: -10, to: now)!,
                descriptionText: "Отказ предохранительного клапана компрессора",
                currentOperatingHours: 1020, failureType: "Внешний", laborHours: 12
            ),
            WorkOrderEntity(
                id: "WO-EPS05", equipmentId: "EQ-005", dispatcherId: "dispatch",
                status: "CLOSED",
                openingDate: calendar.date(byAdding: .day, value: -30, to: now)!,
                closingDate: calendar.date(byAdding: .day, value: -25, to: now)!,
                descriptionText: "Плановое ТО — 500 моточасов",
                currentOperatingHours: 50, failureType: nil, laborHours: 6
            )
        ]
        orders.forEach { context.insert($0) }
    }

    // MARK: - Запчасти

    private static func seedSpareParts(context: ModelContext) {
        let now = Date()
        let parts: [SparePartEntity] = [
            SparePartEntity(id: "SP-001", catalogNumber: "OIL-FILTER-01", name: "Масляный фильтр",
                            uniqueIndex: 1, equipmentId: "EQ-001",
                            installationDate: now, lifeSpanActual: 0, lifeSpanPlanned: 250,
                            cost: 3500, status: "INSTALLED"),
            SparePartEntity(id: "SP-002", catalogNumber: "OIL-FILTER-01", name: "Масляный фильтр",
                            uniqueIndex: 2, equipmentId: "EQ-001",
                            installationDate: nil, lifeSpanActual: 0, lifeSpanPlanned: 250,
                            cost: 3500, status: "REQUESTED"),
            SparePartEntity(id: "SP-003", catalogNumber: "HYD-SEAL-02", name: "Комплект гидравлических уплотнений",
                            uniqueIndex: 1, equipmentId: "EQ-002",
                            installationDate: nil, lifeSpanActual: 0, lifeSpanPlanned: 400,
                            cost: 9200, status: "REQUESTED"),
            SparePartEntity(id: "SP-004", catalogNumber: "BOOM-CYL-03", name: "Цилиндр стрелы",
                            uniqueIndex: 1, equipmentId: "EQ-003",
                            installationDate: nil, lifeSpanActual: 0, lifeSpanPlanned: 2000,
                            cost: 138000, status: "ISSUED"),
            SparePartEntity(id: "SP-005", catalogNumber: "COMP-VALVE-04", name: "Предохранительный клапан компрессора",
                            uniqueIndex: 1, equipmentId: "EQ-004",
                            installationDate: now, lifeSpanActual: 1020, lifeSpanPlanned: 1000,
                            cost: 29000, status: "INSTALLED")
        ]
        parts.forEach { context.insert($0) }
    }
}
