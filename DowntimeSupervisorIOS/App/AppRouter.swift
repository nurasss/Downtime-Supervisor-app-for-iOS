import SwiftUI

struct AppRouter: View {
    @EnvironmentObject private var environment: AppEnvironment
    @StateObject private var sessionStore = SessionStore()

    var body: some View {
        Group {
            if sessionStore.isLoading {
                SessionSplashView()
            } else if let employee = sessionStore.currentEmployee {
                MainTabView(employee: employee)
                    .environmentObject(sessionStore)
            } else {
                LoginView()
                    .environmentObject(sessionStore)
            }
        }
        .task {
            await sessionStore.resolveSession(repository: environment.authRepository)
        }
    }
}

// MARK: - Session Store

@MainActor
final class SessionStore: ObservableObject {
    @Published var currentEmployee: Employee?
    @Published var isLoading = true

    func resolveSession(repository: AuthRepositoryProtocol) async {
        currentEmployee = await repository.currentSession()
        isLoading = false
    }

    func logout(repository: AuthRepositoryProtocol) async {
        await repository.logout()
        currentEmployee = nil
    }
}

// MARK: - Session Splash (while checking saved session)

private struct SessionSplashView: View {
    var body: some View {
        ZStack {
            DSBackground()
            VStack(spacing: DSSpacing.lg) {
                ZStack {
                    Circle()
                        .fill(.ultraThinMaterial)
                        .frame(width: 120, height: 120)
                        .overlay {
                            Circle().fill(
                                LinearGradient(
                                    colors: [.white.opacity(0.55), .white.opacity(0.08)],
                                    startPoint: .topLeading, endPoint: .bottomTrailing
                                )
                            )
                        }
                        .overlay {
                            Circle().stroke(
                                LinearGradient(
                                    colors: [.white.opacity(0.85), .white.opacity(0.20)],
                                    startPoint: .topLeading, endPoint: .bottomTrailing
                                ),
                                lineWidth: 1.5
                            )
                        }
                        .shadow(color: DSColors.primary.opacity(0.25), radius: 24, x: 0, y: 12)
                    Image(systemName: "wrench.and.screwdriver.fill")
                        .font(.system(size: 46, weight: .semibold))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [DSColors.primaryLight, DSColors.primary],
                                startPoint: .topLeading, endPoint: .bottomTrailing
                            )
                        )
                }
                Text("Супервайзер простоев")
                    .font(DSTypography.title1)
                    .foregroundColor(DSColors.onBackground)
                    .multilineTextAlignment(.center)
            }
            .padding(DSSpacing.xxl)
            .glassCard(cornerRadius: DSSpacing.CornerRadius.xl)
            .padding(.horizontal, DSSpacing.xl)
        }
    }
}

// MARK: - Main Tab View (5 tabs)

struct MainTabView: View {
    @EnvironmentObject private var environment: AppEnvironment
    @EnvironmentObject private var sessionStore: SessionStore
    let employee: Employee

    var body: some View {
        TabView {
            DashboardView(employee: employee)
                .tabItem { Label("Главная",   systemImage: "square.grid.2x2.fill") }

            EquipmentListView()
                .tabItem { Label("Техника",   systemImage: "gearshape.2.fill") }

            WorkOrdersView()
                .tabItem { Label("Заявки",    systemImage: "doc.text.fill") }

            InventoryView()
                .tabItem { Label("Склад",     systemImage: "shippingbox.fill") }

            ProfileView(employee: employee)
                .tabItem { Label("Профиль",   systemImage: "person.fill") }
        }
        .tint(DSColors.primary)
        .onAppear { configureTabBarAppearance() }
    }

    private func configureTabBarAppearance() {
        let appearance = UITabBarAppearance()
        appearance.configureWithTransparentBackground()
        appearance.backgroundEffect = UIBlurEffect(style: .systemUltraThinMaterial)
        appearance.backgroundColor  = UIColor.white.withAlphaComponent(0.18)

        let item = UITabBarItemAppearance()
        item.normal.iconColor              = UIColor(DSColors.onTertiary)
        item.normal.titleTextAttributes    = [.foregroundColor: UIColor(DSColors.onTertiary)]
        item.selected.iconColor            = UIColor(DSColors.primary)
        item.selected.titleTextAttributes  = [.foregroundColor: UIColor(DSColors.primary)]
        appearance.stackedLayoutAppearance       = item
        appearance.inlineLayoutAppearance        = item
        appearance.compactInlineLayoutAppearance = item

        UITabBar.appearance().standardAppearance   = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
    }
}
