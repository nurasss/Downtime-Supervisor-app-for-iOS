import Foundation

struct Employee: Identifiable, Codable, Hashable {
    let id: String
    let fullName: String
    let role: UserRole
    let skillLevel: Int

    var displayInitials: String {
        fullName.split(separator: " ")
            .compactMap { $0.first }
            .prefix(2)
            .map { String($0) }
            .joined()
            .uppercased()
    }
}
