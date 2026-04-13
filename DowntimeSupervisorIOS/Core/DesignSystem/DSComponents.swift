import SwiftUI

// MARK: - Liquid Glass Background

struct DSBackground: View {
    var body: some View {
        ZStack {
            // Sky gradient base
            LinearGradient(
                colors: [
                    Color(red: 0.80, green: 0.92, blue: 1.00),
                    Color(red: 0.68, green: 0.85, blue: 0.99),
                    Color(red: 0.56, green: 0.78, blue: 0.97)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            // Liquid glass orb — top-left (blue)
            Circle()
                .fill(DSColors.primary.opacity(0.28))
                .frame(width: 340, height: 340)
                .blur(radius: 80)
                .offset(x: -90, y: -160)

            // Liquid glass orb — mid-right (cyan)
            Circle()
                .fill(DSColors.accent.opacity(0.20))
                .frame(width: 300, height: 300)
                .blur(radius: 70)
                .offset(x: 130, y: 90)

            // Liquid glass orb — bottom-left (light blue)
            Circle()
                .fill(DSColors.primaryLight.opacity(0.22))
                .frame(width: 280, height: 280)
                .blur(radius: 75)
                .offset(x: -50, y: 320)
        }
        // drawingGroup() flattens all layers into one GPU texture — much faster
        .drawingGroup()
        .ignoresSafeArea()
    }
}

// MARK: - Liquid Glass Card Modifier

struct GlassCardModifier: ViewModifier {
    var cornerRadius: CGFloat = DSSpacing.CornerRadius.lg
    var padding: CGFloat? = nil

    func body(content: Content) -> some View {
        content
            .padding(padding ?? 0)
            // Material base
            .background {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(DSColors.surface)
                    .background(
                        .ultraThinMaterial,
                        in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    )
            }
            // Specular highlight (light reflection at top)
            .overlay(alignment: .top) {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                DSColors.glassHighlight.opacity(0.55),
                                DSColors.glassHighlight.opacity(0.00)
                            ],
                            startPoint: .top,
                            endPoint: UnitPoint(x: 0.5, y: 0.45)
                        )
                    )
                    .allowsHitTesting(false)
            }
            // Gradient border (bright top-left → subtle bottom-right)
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(
                        LinearGradient(
                            colors: [
                                DSColors.stroke.opacity(0.95),
                                DSColors.stroke.opacity(0.55),
                                DSColors.stroke.opacity(0.25)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1.5
                    )
            }
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            // Multi-layer depth shadow
            .shadow(color: DSColors.glassShadow.opacity(0.10), radius: 4,  x: 0, y: 2)
            .shadow(color: DSColors.glassShadow.opacity(0.08), radius: 22, x: 0, y: 12)
    }
}

extension View {
    func glassCard(cornerRadius: CGFloat = DSSpacing.CornerRadius.lg, padding: CGFloat? = nil) -> some View {
        modifier(GlassCardModifier(cornerRadius: cornerRadius, padding: padding))
    }
}

// MARK: - Status Badge

struct StatusBadge: View {
    let text: String
    let color: Color

    var body: some View {
        Text(text)
            .font(DSTypography.caption2.weight(.semibold))
            .foregroundColor(DSColors.onBackground)
            .padding(.horizontal, DSSpacing.sm)
            .padding(.vertical, DSSpacing.xs)
            .background(color.opacity(0.20))
            .overlay { Capsule().stroke(color.opacity(0.40), lineWidth: 1) }
            .clipShape(Capsule())
    }
}

// MARK: - KPI Card

struct KPICard: View {
    let title: String
    let value: String
    let subtitle: String?
    let color: Color
    let icon: String

    init(title: String, value: String, subtitle: String? = nil, color: Color = DSColors.primary, icon: String) {
        self.title    = title
        self.value    = value
        self.subtitle = subtitle
        self.color    = color
        self.icon     = icon
    }

    var body: some View {
        VStack(alignment: .leading, spacing: DSSpacing.sm) {
            HStack {
                ZStack {
                    Circle()
                        .fill(color.opacity(0.14))
                        .frame(width: 34, height: 34)
                    Image(systemName: icon)
                        .foregroundColor(color)
                        .font(.system(size: 15, weight: .semibold))
                }
                Spacer()
            }
            Text(value)
                .font(DSTypography.title1)
                .foregroundColor(DSColors.onSurface)
                .lineLimit(1)
                .minimumScaleFactor(0.55)
            Text(title)
                .font(DSTypography.caption)
                .foregroundColor(DSColors.onSecondary)
            if let subtitle {
                Text(subtitle)
                    .font(DSTypography.caption2)
                    .foregroundColor(DSColors.onTertiary)
            }
        }
        .padding(DSSpacing.md)
        .glassCard(cornerRadius: DSSpacing.CornerRadius.md)
    }
}

// MARK: - Section Header

struct SectionHeader: View {
    let title: String
    var body: some View {
        Text(title.uppercased())
            .font(DSTypography.caption.weight(.semibold))
            .foregroundColor(DSColors.onSecondary)
            .padding(.horizontal, DSSpacing.xs)
    }
}

// MARK: - Alert Banner

struct AlertBanner: View {
    let message: String
    let color: Color

    var body: some View {
        HStack(spacing: DSSpacing.sm) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundColor(color)
            Text(message)
                .font(DSTypography.footnote)
                .foregroundColor(DSColors.onSurface)
            Spacer()
        }
        .padding(DSSpacing.md)
        .background(color.opacity(0.10))
        .overlay {
            RoundedRectangle(cornerRadius: DSSpacing.CornerRadius.sm, style: .continuous)
                .stroke(color.opacity(0.25), lineWidth: 1)
        }
        .clipShape(RoundedRectangle(cornerRadius: DSSpacing.CornerRadius.sm, style: .continuous))
    }
}

// MARK: - Primary Button (Liquid Glass style)

struct PrimaryButton: View {
    let title: String
    let isLoading: Bool
    let action: () -> Void

    init(_ title: String, isLoading: Bool = false, action: @escaping () -> Void) {
        self.title     = title
        self.isLoading = isLoading
        self.action    = action
    }

    var body: some View {
        Button(action: action) {
            Group {
                if isLoading {
                    ProgressView().tint(.white)
                } else {
                    Text(title).font(DSTypography.headline)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .foregroundColor(.white)
            .background {
                RoundedRectangle(cornerRadius: DSSpacing.CornerRadius.md, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [DSColors.primaryLight.opacity(0.90), DSColors.primary],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    // Specular highlight on button
                    .overlay(alignment: .top) {
                        RoundedRectangle(cornerRadius: DSSpacing.CornerRadius.md, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [.white.opacity(0.35), .clear],
                                    startPoint: .top,
                                    endPoint: UnitPoint(x: 0.5, y: 0.55)
                                )
                            )
                    }
                    .overlay {
                        RoundedRectangle(cornerRadius: DSSpacing.CornerRadius.md, style: .continuous)
                            .stroke(.white.opacity(0.38), lineWidth: 1.5)
                    }
            }
            .shadow(color: DSColors.primary.opacity(0.30), radius: 8,  x: 0, y: 4)
            .shadow(color: DSColors.primary.opacity(0.15), radius: 22, x: 0, y: 12)
        }
        .disabled(isLoading)
        .opacity(isLoading ? 0.88 : 1)
    }
}

// MARK: - Card Container

struct Card<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        content
            .padding(DSSpacing.md)
            .glassCard(cornerRadius: DSSpacing.CornerRadius.md)
    }
}

// MARK: - Maintenance Alert Row

struct MaintenanceAlertRow: View {
    let trigger: MaintenanceTrigger

    var body: some View {
        HStack(spacing: DSSpacing.sm) {
            ZStack {
                Circle()
                    .fill(DSColors.error.opacity(0.12))
                    .frame(width: 32, height: 32)
                Image(systemName: trigger.systemImage)
                    .foregroundColor(DSColors.error)
                    .font(.system(size: 14, weight: .semibold))
            }
            Text(trigger.rawValue)
                .font(DSTypography.subheadline)
                .foregroundColor(DSColors.onSurface)
            Spacer()
        }
        .padding(DSSpacing.md)
        .background(DSColors.error.opacity(0.07))
        .overlay {
            RoundedRectangle(cornerRadius: DSSpacing.CornerRadius.sm, style: .continuous)
                .stroke(DSColors.error.opacity(0.22), lineWidth: 1)
        }
        .clipShape(RoundedRectangle(cornerRadius: DSSpacing.CornerRadius.sm, style: .continuous))
    }
}
