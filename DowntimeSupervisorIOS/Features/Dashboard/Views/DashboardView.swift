import SwiftUI

struct DashboardView: View {
    @EnvironmentObject private var environment: AppEnvironment
    @StateObject private var viewModel = DashboardViewModel()
    let employee: Employee

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: DSSpacing.lg) {
                    greetingSection
                    kpiSection

                    if !viewModel.maintenanceAlerts.isEmpty {
                        maintenanceAlertsSection
                    }

                    quickActionsSection
                    recentWorkOrdersSection
                }
                .padding(DSSpacing.md)
            }
            .background(DSBackground())
            .navigationTitle("Главная")
            .navigationBarTitleDisplayMode(.large)
            .task {
                await viewModel.load(
                    equipmentRepo: environment.equipmentRepository,
                    workOrderRepo: environment.workOrderRepository,
                    sparePartRepo: environment.sparePartRepository
                )
            }
            .refreshable {
                await viewModel.load(
                    equipmentRepo: environment.equipmentRepository,
                    workOrderRepo: environment.workOrderRepository,
                    sparePartRepo: environment.sparePartRepository
                )
            }
        }
    }

    // MARK: - Greeting

    private var greetingSection: some View {
        HStack(spacing: DSSpacing.md) {
            VStack(alignment: .leading, spacing: DSSpacing.xs) {
                Text("\(timeOfDayGreeting),")
                    .font(DSTypography.subheadline)
                    .foregroundColor(DSColors.onSecondary)
                Text(employee.fullName)
                    .font(DSTypography.title1)
                    .foregroundColor(DSColors.onBackground)
                HStack(spacing: DSSpacing.xs) {
                    Image(systemName: employee.role.systemImage)
                    Text(employee.role.displayName)
                }
                .font(DSTypography.footnote)
                .foregroundColor(DSColors.primary)
            }
            Spacer()
            ZStack {
                Circle()
                    .fill(.ultraThinMaterial)
                    .frame(width: 52, height: 52)
                    .overlay {
                        Circle().fill(
                            LinearGradient(
                                colors: [.white.opacity(0.55), .white.opacity(0.10)],
                                startPoint: .topLeading, endPoint: .bottomTrailing
                            )
                        )
                    }
                    .overlay {
                        Circle().stroke(DSColors.stroke, lineWidth: 1)
                    }
                Text(employee.displayInitials)
                    .font(DSTypography.headline)
                    .foregroundColor(DSColors.primary)
            }
        }
        .padding(DSSpacing.md)
        .glassCard(cornerRadius: DSSpacing.CornerRadius.lg)
    }

    private var timeOfDayGreeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 0..<12: return "Доброе утро"
        case 12..<17: return "Добрый день"
        default:      return "Добрый вечер"
        }
    }

    // MARK: - KPI Cards

    private var kpiSection: some View {
        VStack(alignment: .leading, spacing: DSSpacing.sm) {
            SectionHeader(title: "Сводка")
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: DSSpacing.sm) {
                KPICard(
                    title: "Активные заявки",
                    value: "\(viewModel.activeWorkOrdersCount)",
                    color: DSColors.warning,
                    icon: "doc.text.fill"
                )
                KPICard(
                    title: "Критичное ТО",
                    value: "\(viewModel.criticalMaintenanceCount)",
                    color: DSColors.error,
                    icon: "exclamationmark.triangle.fill"
                )
                KPICard(
                    title: "Единиц техники",
                    value: "\(viewModel.equipment.count)",
                    color: DSColors.primary,
                    icon: "gearshape.2.fill"
                )
                KPICard(
                    title: "Запросов на детали",
                    value: "\(viewModel.requestedPartsCount)",
                    color: DSColors.success,
                    icon: "shippingbox.fill"
                )
            }
        }
    }

    // MARK: - Maintenance Alerts

    private var maintenanceAlertsSection: some View {
        VStack(alignment: .leading, spacing: DSSpacing.sm) {
            SectionHeader(title: "Требуется внимание")
            ForEach(viewModel.maintenanceAlerts, id: \.0.id) { (eq, triggers) in
                VStack(alignment: .leading, spacing: DSSpacing.xs) {
                    Text(eq.name)
                        .font(DSTypography.headline)
                        .foregroundColor(DSColors.onSurface)
                    ForEach(triggers, id: \.rawValue) { trigger in
                        MaintenanceAlertRow(trigger: trigger)
                    }
                }
                .padding(DSSpacing.md)
                .glassCard(cornerRadius: DSSpacing.CornerRadius.md)
            }
        }
    }

    // MARK: - Quick Actions

    private var quickActionsSection: some View {
        VStack(alignment: .leading, spacing: DSSpacing.sm) {
            SectionHeader(title: "Быстрые действия")
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: DSSpacing.sm) {
                NavigationLink(destination: CreateWorkOrderView()) {
                    QuickActionTile(title: "Новая заявка",  icon: "plus.circle.fill",        color: DSColors.primary)
                }
                NavigationLink(destination: WarehouseRequestsView()) {
                    QuickActionTile(title: "Очередь склада", icon: "shippingbox.fill",       color: DSColors.success)
                }
                NavigationLink(destination: MechanicWorkOrdersView(employee: employee)) {
                    QuickActionTile(title: "Механик",        icon: "wrench.fill",            color: DSColors.warning)
                }
                NavigationLink(destination: AnalyticsView()) {
                    QuickActionTile(title: "Аналитика",      icon: "chart.bar.fill",         color: DSColors.secondary)
                }
            }
        }
    }

    // MARK: - Recent Work Orders

    private var recentWorkOrdersSection: some View {
        VStack(alignment: .leading, spacing: DSSpacing.sm) {
            SectionHeader(title: "Последние заявки")
            if viewModel.isLoading {
                ProgressView().frame(maxWidth: .infinity)
            } else if viewModel.recentWorkOrders.isEmpty {
                Text("Пока нет заявок.")
                    .font(DSTypography.body)
                    .foregroundColor(DSColors.onSecondary)
                    .frame(maxWidth: .infinity)
                    .padding()
            } else {
                ForEach(viewModel.recentWorkOrders) { wo in
                    NavigationLink(destination: WorkOrderDetailView(workOrder: wo)) {
                        WorkOrderRow(workOrder: wo)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}

// MARK: - Quick Action Tile

private struct QuickActionTile: View {
    let title: String
    let icon: String
    let color: Color

    var body: some View {
        HStack(spacing: DSSpacing.sm) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.14))
                    .frame(width: 36, height: 36)
                Image(systemName: icon)
                    .foregroundColor(color)
                    .font(.system(size: 16, weight: .semibold))
            }
            Text(title)
                .font(DSTypography.subheadline.weight(.medium))
                .foregroundColor(DSColors.onSurface)
                .multilineTextAlignment(.leading)
            Spacer()
        }
        .padding(DSSpacing.md)
        .frame(maxWidth: .infinity)
        .glassCard(cornerRadius: DSSpacing.CornerRadius.md)
    }
}

// MARK: - Work Order Row (shared)

struct WorkOrderRow: View {
    let workOrder: WorkOrder

    var body: some View {
        HStack(spacing: DSSpacing.md) {
            VStack(alignment: .leading, spacing: DSSpacing.xs) {
                Text(workOrder.id)
                    .font(DSTypography.headline)
                    .foregroundColor(DSColors.onSurface)
                Text(workOrder.description)
                    .font(DSTypography.subheadline)
                    .foregroundColor(DSColors.onSecondary)
                    .lineLimit(1)
                Text(workOrder.openingDate.shortFormatted)
                    .font(DSTypography.caption)
                    .foregroundColor(DSColors.onTertiary)
            }
            Spacer()
            StatusBadge(
                text: workOrder.status.displayName,
                color: workOrder.status.color
            )
        }
        .padding(DSSpacing.md)
        .glassCard(cornerRadius: DSSpacing.CornerRadius.md)
    }
}
