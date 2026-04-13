import SwiftData
import Foundation

@MainActor
final class LocalAuthRepository: AuthRepositoryProtocol {
    private let context: ModelContext
    private let sessionKey = "ds_current_user_id"

    init(context: ModelContext) {
        self.context = context
    }

    func login(username: String, password: String) async throws -> Employee {
        guard password == "admin" else { throw AuthError.invalidCredentials }

        let normalised = username.lowercased().trimmingCharacters(in: .whitespaces)
        let roleMap: [String: String] = [
            "dispatch":  "Dispatcher",
            "mechanic":  "Mechanic",
            "warehouse": "Warehouse Worker",
            "admin":     "Admin"
        ]

        guard let roleName = roleMap[normalised] else { throw AuthError.unknownRole }

        // Find employee in local store
        let descriptor = FetchDescriptor<EmployeeEntity>(
            predicate: #Predicate { $0.role == roleName }
        )
        if let entity = try? context.fetch(descriptor).first {
            UserDefaults.standard.set(entity.id, forKey: sessionKey)
            return EmployeeMapper.toDomain(entity)
        }

        // Fallback: create on the fly (should not happen after seed)
        let entity = EmployeeEntity(
            id: normalised,
            fullName: normalised.capitalized,
            role: roleName,
            skillLevel: 1
        )
        context.insert(entity)
        try? context.save()
        UserDefaults.standard.set(entity.id, forKey: sessionKey)
        return EmployeeMapper.toDomain(entity)
    }

    func logout() async {
        UserDefaults.standard.removeObject(forKey: sessionKey)
    }

    func currentSession() async -> Employee? {
        guard let userId = UserDefaults.standard.string(forKey: sessionKey) else { return nil }
        let descriptor = FetchDescriptor<EmployeeEntity>(
            predicate: #Predicate { $0.id == userId }
        )
        guard let entity = try? context.fetch(descriptor).first else { return nil }
        return EmployeeMapper.toDomain(entity)
    }
}
