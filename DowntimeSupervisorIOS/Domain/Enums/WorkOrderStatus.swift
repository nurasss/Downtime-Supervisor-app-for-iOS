import SwiftUI

enum WorkOrderStatus: String, Codable, CaseIterable {
    case open = "OPEN"
    case inProgress = "IN_PROGRESS"
    case waitingForParts = "WAITING_FOR_PARTS"
    case completed = "COMPLETED"
    case closed = "CLOSED"

    var displayName: String {
        switch self {
        case .open: return "Открыта"
        case .inProgress: return "В работе"
        case .waitingForParts: return "Ожидает детали"
        case .completed: return "Выполнена"
        case .closed: return "Закрыта"
        }
    }

    var color: Color {
        switch self {
        case .open: return DSColors.warning
        case .inProgress: return DSColors.primary
        case .waitingForParts: return .orange
        case .completed: return DSColors.success
        case .closed: return DSColors.secondary
        }
    }

    var isActive: Bool {
        switch self {
        case .open, .inProgress, .waitingForParts: return true
        case .completed, .closed: return false
        }
    }
}
