import Foundation

protocol AuthRepositoryProtocol {
    func login(username: String, password: String) async throws -> Employee
    func logout() async
    func currentSession() async -> Employee?
}

enum AuthError: LocalizedError {
    case invalidCredentials
    case unknownRole

    var errorDescription: String? {
        switch self {
        case .invalidCredentials: return "Неверный логин или пароль."
        case .unknownRole: return "Неизвестная роль. Доступные логины: диспетчер · механик · склад · администратор."
        }
    }
}
