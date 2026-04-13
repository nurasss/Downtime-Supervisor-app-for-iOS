import SwiftUI
import SwiftData

@main
struct DowntimeSupervisorApp: App {
    // nil until AppEnvironment finishes initialising (off the first render)
    @State private var environment: AppEnvironment?

    var body: some Scene {
        WindowGroup {
            ZStack {
                if let env = environment {
                    AppRouter()
                        .environmentObject(env)
                        .modelContainer(env.container)
                        .transition(.opacity)
                } else {
                    // Renders immediately — AppEnvironment loads behind it
                    AppBootSplash()
                }
            }
            // Start AppEnvironment AFTER the first frame so splash is visible
            .task {
                environment = AppEnvironment()
            }
            .animation(.easeInOut(duration: 0.35), value: environment != nil)
        }
    }
}

// MARK: - Boot Splash (shown while AppEnvironment loads)

private struct AppBootSplash: View {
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
                ProgressView()
                    .tint(DSColors.primary)
                    .scaleEffect(1.1)
            }
            .padding(DSSpacing.xxl)
            .glassCard(cornerRadius: DSSpacing.CornerRadius.xl)
            .padding(.horizontal, DSSpacing.xl)
        }
    }
}
