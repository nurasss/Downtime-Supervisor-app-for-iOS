import SwiftUI

@MainActor
final class ProfileViewModel: ObservableObject {
    @Published var colorScheme: ColorScheme? = nil

    func toggleTheme() {
        colorScheme = (colorScheme == .dark) ? .light : .dark
    }

    var themeName: String {
        switch colorScheme {
        case .dark: return "Тёмная"
        case .light: return "Светлая"
        case .none: return "Системная"
        default: return "Системная"
        }
    }
}
