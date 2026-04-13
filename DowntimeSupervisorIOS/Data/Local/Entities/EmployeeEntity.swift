import SwiftData
import Foundation

@Model
final class EmployeeEntity {
    @Attribute(.unique) var id: String
    var fullName: String
    var role: String
    var skillLevel: Int

    init(id: String, fullName: String, role: String, skillLevel: Int) {
        self.id = id
        self.fullName = fullName
        self.role = role
        self.skillLevel = skillLevel
    }
}
