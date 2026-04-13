import Foundation

protocol EquipmentRepositoryProtocol {
    func fetchAllEquipment() async throws -> [Equipment]
    func fetchEquipment(id: String) async throws -> Equipment?
    func saveEquipment(_ equipment: Equipment) async throws
    func updateCounters(equipmentId: String, ice: Double, drifter: Double, compressor: Double) async throws
}

enum EquipmentError: LocalizedError {
    case notFound
    case countersCannotDecrease

    var errorDescription: String? {
        switch self {
        case .notFound: return "Оборудование не найдено."
        case .countersCannotDecrease: return "Показания счётчиков не могут быть меньше предыдущих значений."
        }
    }
}
