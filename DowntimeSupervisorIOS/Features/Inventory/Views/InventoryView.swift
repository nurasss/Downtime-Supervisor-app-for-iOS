import SwiftUI

struct InventoryView: View {
    @EnvironmentObject private var environment: AppEnvironment
    @StateObject private var viewModel = InventoryViewModel()

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Status filter chips
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: DSSpacing.sm) {
                        FilterChip(title: "Все", isSelected: viewModel.selectedStatus == nil) {
                            viewModel.selectedStatus = nil
                        }
                        ForEach(SparePartStatus.allCases, id: \.self) { status in
                            FilterChip(
                                title: status.displayName,
                                isSelected: viewModel.selectedStatus == status
                            ) {
                                viewModel.selectedStatus = viewModel.selectedStatus == status ? nil : status
                            }
                        }
                    }
                    .padding(.horizontal, DSSpacing.md)
                    .padding(.vertical, DSSpacing.sm)
                }
                .background(Color.clear)

                if viewModel.isLoading {
                    Spacer()
                    ProgressView()
                    Spacer()
                } else if viewModel.filtered.isEmpty {
                    Spacer()
                    VStack(spacing: DSSpacing.md) {
                        Image(systemName: "shippingbox")
                            .font(.system(size: 48))
                            .foregroundColor(DSColors.onTertiary)
                        Text("Позиции не найдены")
                            .font(DSTypography.body)
                            .foregroundColor(DSColors.onSecondary)
                    }
                    Spacer()
                } else {
                    List(viewModel.filtered) { part in
                        InventoryPartRow(part: part)
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                            .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16))
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                }
            }
            .background(DSBackground())
            .navigationTitle("Склад")
            .searchable(text: $viewModel.searchText, prompt: "Поиск по названию или артикулу...")
            .task    { await viewModel.load(repository: environment.sparePartRepository) }
            .refreshable { await viewModel.load(repository: environment.sparePartRepository) }
        }
    }
}

// MARK: - Inventory Part Row

private struct InventoryPartRow: View {
    let part: SparePart

    private var isExpired: Bool {
        part.lifeSpanPlanned > 0 && part.lifeSpanActual >= part.lifeSpanPlanned
    }

    var body: some View {
        HStack(spacing: DSSpacing.md) {
            ZStack {
                RoundedRectangle(cornerRadius: DSSpacing.CornerRadius.sm)
                    .fill(part.status.color.opacity(0.12))
                    .frame(width: 48, height: 48)
                Image(systemName: "shippingbox.fill")
                    .foregroundColor(part.status.color)
                    .font(.system(size: 20))
            }

            VStack(alignment: .leading, spacing: DSSpacing.xs) {
                HStack(spacing: DSSpacing.xs) {
                    Text(part.displayName)
                        .font(DSTypography.headline)
                        .foregroundColor(DSColors.onSurface)
                    if isExpired {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundColor(DSColors.error)
                            .font(.caption)
                    }
                }
                Text("Артикул: \(part.catalogNumber)")
                    .font(DSTypography.caption)
                    .foregroundColor(DSColors.onSecondary)
                Text("Техника: \(part.equipmentId)")
                    .font(DSTypography.caption)
                    .foregroundColor(DSColors.onTertiary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: DSSpacing.xs) {
                StatusBadge(text: part.status.displayName, color: part.status.color)
                if part.cost > 0 {
                    Text(part.cost.currencyFormatted)
                        .font(DSTypography.caption2)
                        .foregroundColor(DSColors.onTertiary)
                }
            }
        }
        .padding(DSSpacing.md)
        .glassCard(cornerRadius: DSSpacing.CornerRadius.md)
    }
}
