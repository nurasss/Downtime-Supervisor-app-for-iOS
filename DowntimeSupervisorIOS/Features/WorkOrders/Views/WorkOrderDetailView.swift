import SwiftUI

struct WorkOrderDetailView: View {
    let workOrder: WorkOrder

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DSSpacing.lg) {
                StatusBanner(status: workOrder.status)
                infoSection
                datesSection
                countersSection

                if let failureType = workOrder.failureType {
                    Card {
                        VStack(alignment: .leading, spacing: DSSpacing.md) {
                            Text("Тип отказа")
                                .font(DSTypography.headline)
                                .foregroundColor(DSColors.onSurface)
                            Divider()
                            Text(failureType)
                                .font(DSTypography.body)
                                .foregroundColor(DSColors.onSurface)
                        }
                    }
                }
            }
            .padding(DSSpacing.md)
        }
        .background(DSBackground())
        .navigationTitle("Заявка \(workOrder.id)")
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - Info Section

    private var infoSection: some View {
        Card {
            VStack(alignment: .leading, spacing: DSSpacing.md) {
                Text("Детали заявки")
                    .font(DSTypography.headline)
                    .foregroundColor(DSColors.onSurface)
                Divider()
                infoRow(label: "Техника",      value: workOrder.equipmentId)
                infoRow(label: "Диспетчер",    value: workOrder.dispatcherId)
                if let mechanic = workOrder.mechanicId {
                    infoRow(label: "Механик",  value: mechanic)
                }
                if let warehouse = workOrder.warehouseWorkerId {
                    infoRow(label: "Склад",    value: warehouse)
                }
                infoRow(label: "Описание",     value: workOrder.description)
                if workOrder.laborHours > 0 {
                    infoRow(label: "Трудозатраты", value: workOrder.laborHours.hoursFormatted)
                }
            }
        }
    }

    private var datesSection: some View {
        Card {
            VStack(alignment: .leading, spacing: DSSpacing.md) {
                Text("Хронология")
                    .font(DSTypography.headline)
                    .foregroundColor(DSColors.onSurface)
                Divider()
                infoRow(label: "Открыта", value: workOrder.openingDate.mediumFormatted)
                if let closed = workOrder.closingDate {
                    infoRow(label: "Закрыта", value: closed.mediumFormatted)
                }
            }
        }
    }

    private var countersSection: some View {
        Card {
            VStack(alignment: .leading, spacing: DSSpacing.md) {
                Text("Наработка на момент открытия")
                    .font(DSTypography.headline)
                    .foregroundColor(DSColors.onSurface)
                Divider()
                infoRow(label: "Часы", value: workOrder.currentOperatingHours.hoursFormatted)
            }
        }
    }

    @ViewBuilder
    private func infoRow(label: String, value: String) -> some View {
        HStack(alignment: .top) {
            Text(label)
                .font(DSTypography.subheadline)
                .foregroundColor(DSColors.onSecondary)
                .frame(width: 120, alignment: .leading)
            Text(value)
                .font(DSTypography.subheadline)
                .foregroundColor(DSColors.onSurface)
                .multilineTextAlignment(.leading)
            Spacer()
        }
    }
}

// MARK: - Status Banner

private struct StatusBanner: View {
    let status: WorkOrderStatus

    var body: some View {
        HStack(spacing: DSSpacing.sm) {
            ZStack {
                Circle()
                    .fill(status.color.opacity(0.14))
                    .frame(width: 34, height: 34)
                Image(systemName: status.isActive ? "clock.fill" : "checkmark.circle.fill")
                    .foregroundColor(status.color)
                    .font(.system(size: 15, weight: .semibold))
            }
            Text(status.displayName)
                .font(DSTypography.headline)
                .foregroundColor(status.color)
            Spacer()
        }
        .padding(DSSpacing.md)
        .background(status.color.opacity(0.10))
        .overlay {
            RoundedRectangle(cornerRadius: DSSpacing.CornerRadius.md, style: .continuous)
                .stroke(status.color.opacity(0.25), lineWidth: 1)
        }
        .clipShape(RoundedRectangle(cornerRadius: DSSpacing.CornerRadius.md, style: .continuous))
    }
}
