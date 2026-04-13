import SwiftUI

struct EquipmentDetailView: View {
    @EnvironmentObject private var environment: AppEnvironment
    @StateObject private var viewModel: EquipmentDetailViewModel

    init(equipment: Equipment) {
        _viewModel = StateObject(wrappedValue: EquipmentDetailViewModel(equipment: equipment))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DSSpacing.lg) {
                headerSection
                countersSection

                if !viewModel.equipment.maintenanceTriggers.isEmpty {
                    maintenanceSection
                }

                activeWorkOrderSection
                sparePartsSection
            }
            .padding(DSSpacing.md)
        }
        .background(DSBackground())
        .navigationTitle(viewModel.equipment.name)
        .navigationBarTitleDisplayMode(.large)
        .task {
            await viewModel.load(
                workOrderRepo: environment.workOrderRepository,
                sparePartRepo: environment.sparePartRepository
            )
        }
    }

    // MARK: - Header

    private var headerSection: some View {
        Card {
            HStack(spacing: DSSpacing.md) {
                ZStack {
                    Circle()
                        .fill(DSColors.primary.opacity(0.12))
                        .frame(width: 56, height: 56)
                    Image(systemName: "gearshape.2.fill")
                        .font(.title2)
                        .foregroundColor(DSColors.primary)
                }
                VStack(alignment: .leading, spacing: DSSpacing.xs) {
                    Text(viewModel.equipment.name)
                        .font(DSTypography.title2)
                        .foregroundColor(DSColors.onSurface)
                    Text(viewModel.equipment.type)
                        .font(DSTypography.subheadline)
                        .foregroundColor(DSColors.onSecondary)
                    Text("Номер: \(viewModel.equipment.id)")
                        .font(DSTypography.caption)
                        .foregroundColor(DSColors.onTertiary)
                }
                Spacer()
            }
        }
    }

    // MARK: - Counters

    private var countersSection: some View {
        VStack(alignment: .leading, spacing: DSSpacing.sm) {
            SectionHeader(title: "Счётчики наработки")
            LazyVGrid(
                columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())],
                spacing: DSSpacing.sm
            ) {
                CounterCard(label: "Часы ДВС",         value: viewModel.equipment.iceCounter,        threshold: 250)
                CounterCard(label: "Часы дрифтера",    value: viewModel.equipment.drifterCounter,    threshold: 400)
                CounterCard(label: "Часы компрессора", value: viewModel.equipment.compressorCounter, threshold: 1000)
            }
        }
    }

    // MARK: - Maintenance

    private var maintenanceSection: some View {
        VStack(alignment: .leading, spacing: DSSpacing.sm) {
            SectionHeader(title: "Необходимое обслуживание")
            ForEach(viewModel.equipment.maintenanceTriggers, id: \.rawValue) { trigger in
                MaintenanceAlertRow(trigger: trigger)
            }
        }
    }

    // MARK: - Active Work Order

    private var activeWorkOrderSection: some View {
        VStack(alignment: .leading, spacing: DSSpacing.sm) {
            SectionHeader(title: "Активная заявка")
            if let wo = viewModel.activeWorkOrder {
                NavigationLink(destination: WorkOrderDetailView(workOrder: wo)) {
                    WorkOrderRow(workOrder: wo)
                }
                .buttonStyle(.plain)
            } else {
                HStack {
                    Text("Активной заявки нет")
                        .font(DSTypography.body)
                        .foregroundColor(DSColors.onSecondary)
                    Spacer()
                    NavigationLink("Создать") {
                        CreateWorkOrderView(preselectedEquipment: viewModel.equipment)
                    }
                    .font(DSTypography.subheadline.weight(.semibold))
                    .foregroundColor(DSColors.primary)
                }
                .padding(DSSpacing.md)
                .glassCard(cornerRadius: DSSpacing.CornerRadius.md)
            }
        }
    }

    // MARK: - Spare Parts

    private var sparePartsSection: some View {
        VStack(alignment: .leading, spacing: DSSpacing.sm) {
            SectionHeader(title: "Запчасти (\(viewModel.spareParts.count))")
            if viewModel.spareParts.isEmpty {
                Text("Запчасти ещё не зарегистрированы.")
                    .font(DSTypography.body)
                    .foregroundColor(DSColors.onSecondary)
                    .padding()
            } else {
                ForEach(viewModel.spareParts) { part in
                    SparePartRow(part: part)
                }
            }
        }
    }
}

// MARK: - Counter Card

private struct CounterCard: View {
    let label: String
    let value: Double
    let threshold: Double

    private var progress: Double { min(value / threshold, 1.0) }
    private var isOverdue: Bool  { value >= threshold }
    private var color: Color     { isOverdue ? DSColors.error : DSColors.primary }

    var body: some View {
        VStack(spacing: DSSpacing.xs) {
            Text(String(format: "%.0f", value))
                .font(DSTypography.title2)
                .foregroundColor(color)
            Text(label)
                .font(DSTypography.caption2)
                .foregroundColor(DSColors.onSecondary)
                .multilineTextAlignment(.center)
            ProgressView(value: progress)
                .tint(color)
                .scaleEffect(x: 1, y: 1.5)
            Text("/ \(Int(threshold)) ч")
                .font(DSTypography.caption2)
                .foregroundColor(DSColors.onTertiary)
        }
        .padding(DSSpacing.md)
        .glassCard(cornerRadius: DSSpacing.CornerRadius.md)
    }
}

// MARK: - Spare Part Row

struct SparePartRow: View {
    let part: SparePart

    var body: some View {
        HStack(spacing: DSSpacing.md) {
            VStack(alignment: .leading, spacing: DSSpacing.xs) {
                Text(part.displayName)
                    .font(DSTypography.headline)
                    .foregroundColor(DSColors.onSurface)
                Text("Артикул: \(part.catalogNumber)")
                    .font(DSTypography.caption)
                    .foregroundColor(DSColors.onSecondary)
                if part.cost > 0 {
                    Text(part.cost.currencyFormatted)
                        .font(DSTypography.caption)
                        .foregroundColor(DSColors.onTertiary)
                }
            }
            Spacer()
            StatusBadge(text: part.status.displayName, color: part.status.color)
        }
        .padding(DSSpacing.md)
        .glassCard(cornerRadius: DSSpacing.CornerRadius.sm)
    }
}
