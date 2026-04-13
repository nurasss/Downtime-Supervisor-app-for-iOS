import Foundation

@MainActor
final class LoginViewModel: ObservableObject {
    @Published var username = ""
    @Published var password = ""
    @Published var isLoading = false
    @Published var errorMessage: String?

    var isFormValid: Bool {
        !username.trimmingCharacters(in: .whitespaces).isEmpty && !password.isEmpty
    }

    func login(repository: AuthRepositoryProtocol, onSuccess: (Employee) -> Void) async {
        guard isFormValid else {
            errorMessage = "Введите логин и пароль."
            return
        }
        isLoading = true
        errorMessage = nil
        do {
            let employee = try await repository.login(username: username, password: password)
            onSuccess(employee)
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
}
