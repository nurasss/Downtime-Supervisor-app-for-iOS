import SwiftUI

struct ProfileView: View {
    @EnvironmentObject private var environment: AppEnvironment
    @EnvironmentObject private var sessionStore: SessionStore
    @StateObject private var viewModel = ProfileViewModel()
    let employee: Employee

    var body: some View {
        NavigationStack {
            List {
                // Avatar + Info
                Section {
                    HStack(spacing: DSSpacing.md) {
                        ZStack {
                            Circle()
                                .fill(.ultraThinMaterial)
                                .frame(width: 68, height: 68)
                                .overlay {
                                    Circle().fill(
                                        LinearGradient(
                                            colors: [DSColors.primaryLight.opacity(0.35), DSColors.primary.opacity(0.15)],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                }
                                .overlay {
                                    Circle().stroke(
                                        LinearGradient(
                                            colors: [.white.opacity(0.8), DSColors.primary.opacity(0.3)],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        ),
                                        lineWidth: 1.5
                                    )
                                }
                                .shadow(color: DSColors.primary.opacity(0.20), radius: 12, x: 0, y: 6)
                            Text(employee.displayInitials)
                                .font(DSTypography.title2)
                                .foregroundColor(DSColors.primary)
                        }
                        VStack(alignment: .leading, spacing: DSSpacing.xs) {
                            Text(employee.fullName)
                                .font(DSTypography.title3)
                                .foregroundColor(DSColors.onSurface)
                            Text(employee.role.displayName)
                                .font(DSTypography.subheadline)
                                .foregroundColor(DSColors.primary)
                            Text("Уровень навыка: \(employee.skillLevel)")
                                .font(DSTypography.caption)
                                .foregroundColor(DSColors.onSecondary)
                        }
                    }
                    .padding(.vertical, DSSpacing.sm)
                }

                // Account Details
                Section("Аккаунт") {
                    LabeledContent("Идентификатор", value: employee.id)
                    LabeledContent("Роль",          value: employee.role.displayName)
                }

                Section("Внешний вид") {
                    HStack {
                        Label("Тема", systemImage: "circle.lefthalf.filled")
                        Spacer()
                        Menu(viewModel.themeName) {
                            Button("Системная") { viewModel.colorScheme = nil    }
                            Button("Светлая")   { viewModel.colorScheme = .light }
                            Button("Тёмная")    { viewModel.colorScheme = .dark  }
                        }
                        .foregroundColor(DSColors.primary)
                    }
                }

                Section("Приложение") {
                    LabeledContent("Версия",   value: "1.0.0")
                    LabeledContent("Платформа", value: "iOS")
                    LabeledContent("Режим",    value: "Локальный / офлайн")
                }

                Section {
                    Button(role: .destructive) {
                        Task {
                            await sessionStore.logout(repository: environment.authRepository)
                        }
                    } label: {
                        Label("Выйти из аккаунта",
                              systemImage: "rectangle.portrait.and.arrow.right")
                    }
                }
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .background(DSBackground())
            .navigationTitle("Профиль")
            .preferredColorScheme(viewModel.colorScheme)
        }
    }
}
