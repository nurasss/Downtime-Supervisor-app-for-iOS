import SwiftUI

enum SparePartStatus: String, Codable, CaseIterable {
    case requested = "REQUESTED"
    case issued = "ISSUED"
    case installed = "INSTALLED"

    var displayName: String {
        switch self {
        case .requested: return "Запрошена"
        case .issued: return "Выдана"
        case .installed: return "Установлена"
        }
    }

    var color: Color {
        switch self {
        case .requested: return DSColors.warning
        case .issued: return DSColors.primary
        case .installed: return DSColors.success
        }
    }
}
