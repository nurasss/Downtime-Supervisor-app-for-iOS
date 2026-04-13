import Foundation

enum UserRole: String, Codable, CaseIterable {
    case dispatcher = "Dispatcher"
    case mechanic = "Mechanic"
    case warehouseWorker = "Warehouse Worker"
    case admin = "Admin"

    var displayName: String {
        switch self {
        case .dispatcher: return "Диспетчер"
        case .mechanic: return "Механик"
        case .warehouseWorker: return "Склад"
        case .admin: return "Администратор"
        }
    }

    var systemImage: String {
        switch self {
        case .dispatcher: return "person.badge.clock"
        case .mechanic: return "wrench.fill"
        case .warehouseWorker: return "shippingbox.fill"
        case .admin: return "shield.fill"
        }
    }
}
