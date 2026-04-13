import Foundation

struct Equipment: Identifiable, Codable, Hashable {
    let id: String
    let name: String
    let type: String
    let iceCounter: Double
    let drifterCounter: Double
    let compressorCounter: Double

    var maintenanceTriggers: [MaintenanceTrigger] {
        var result: [MaintenanceTrigger] = []
        if iceCounter >= 250 { result.append(.iceService) }
        if drifterCounter >= 400 { result.append(.drifterCheck) }
        if compressorCounter >= 1000 { result.append(.compressorOverhaul) }
        return result
    }

    var hasCriticalMaintenance: Bool { !maintenanceTriggers.isEmpty }
}

enum MaintenanceTrigger: String, CaseIterable {
    case iceService = "Требуется ТО ДВС на 250 ч"
    case drifterCheck = "Проверить дрифтер: смазка и уплотнения"
    case compressorOverhaul = "Требуется капитальный ремонт компрессора"

    var threshold: Double {
        switch self {
        case .iceService: return 250
        case .drifterCheck: return 400
        case .compressorOverhaul: return 1000
        }
    }

    var systemImage: String {
        switch self {
        case .iceService: return "flame.fill"
        case .drifterCheck: return "drop.fill"
        case .compressorOverhaul: return "fan.fill"
        }
    }
}
