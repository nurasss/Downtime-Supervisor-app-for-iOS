import SwiftUI

struct LoginView: View {
    @EnvironmentObject private var environment: AppEnvironment
    @EnvironmentObject private var sessionStore: SessionStore
    @StateObject private var viewModel = LoginViewModel()

    var body: some View {
        ZStack {
            DSBackground()

            ScrollView {
                VStack(spacing: DSSpacing.xl) {

                    // Logo block
                    VStack(spacing: DSSpacing.md) {
                        ZStack {
                            Circle()
                                .fill(.ultraThinMaterial)
                                .frame(width: 120, height: 120)
                                .overlay {
                                    Circle()
                                        .fill(
                                            LinearGradient(
                                                colors: [.white.opacity(0.55), .white.opacity(0.08)],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            )
                                        )
                                }
                                .overlay {
                                    Circle().stroke(
                                        LinearGradient(
                                            colors: [.white.opacity(0.85), .white.opacity(0.25)],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        ),
                                        lineWidth: 1.5
                                    )
                                }
                                .shadow(color: DSColors.primary.opacity(0.25), radius: 24, x: 0, y: 12)

                            Image(systemName: "wrench.and.screwdriver.fill")
                                .font(.system(size: 52, weight: .semibold))
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [DSColors.primaryLight, DSColors.primary],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                        }

                        Text("Супервайзер простоев")
                            .font(DSTypography.largeTitle)
                            .foregroundColor(DSColors.onBackground)
                            .multilineTextAlignment(.center)

                        Text("Управление техобслуживанием и простоями")
                            .font(DSTypography.subheadline)
                            .foregroundColor(DSColors.onSecondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top, DSSpacing.xxl)

                    // Login form
                    VStack(spacing: DSSpacing.md) {
                        VStack(alignment: .leading, spacing: DSSpacing.xs) {
                            Text("Логин")
                                .font(DSTypography.footnote.weight(.semibold))
                                .foregroundColor(DSColors.onSecondary)
                            TextField("Имя пользователя", text: $viewModel.username)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                                .padding(DSSpacing.md)
                                .glassCard(cornerRadius: DSSpacing.CornerRadius.sm)
                        }

                        VStack(alignment: .leading, spacing: DSSpacing.xs) {
                            Text("Пароль")
                                .font(DSTypography.footnote.weight(.semibold))
                                .foregroundColor(DSColors.onSecondary)
                            SecureField("Введите пароль", text: $viewModel.password)
                                .padding(DSSpacing.md)
                                .glassCard(cornerRadius: DSSpacing.CornerRadius.sm)
                        }

                        if let error = viewModel.errorMessage {
                            AlertBanner(message: error, color: DSColors.error)
                        }

                        PrimaryButton("Войти", isLoading: viewModel.isLoading) {
                            Task {
                                await viewModel.login(repository: environment.authRepository) { employee in
                                    sessionStore.currentEmployee = employee
                                }
                            }
                        }
                        .padding(.top, DSSpacing.sm)
                    }
                    .padding(DSSpacing.lg)
                    .glassCard(cornerRadius: DSSpacing.CornerRadius.xl)
                    .padding(.horizontal, DSSpacing.md)

                    // Demo credentials hint
                    VStack(spacing: DSSpacing.xs) {
                        Label("Демо-доступ", systemImage: "info.circle")
                            .font(DSTypography.caption.weight(.semibold))
                            .foregroundColor(DSColors.onSecondary)
                        Text("диспетчер · механик · склад · администратор")
                            .font(DSTypography.caption)
                            .foregroundColor(DSColors.onTertiary)
                        Text("Пароль: admin")
                            .font(DSTypography.caption)
                            .foregroundColor(DSColors.onTertiary)
                    }
                    .padding(DSSpacing.md)
                    .glassCard(cornerRadius: DSSpacing.CornerRadius.lg)
                    .padding(.horizontal, DSSpacing.md)
                    .padding(.bottom, DSSpacing.xl)
                }
            }
        }
    }
}
