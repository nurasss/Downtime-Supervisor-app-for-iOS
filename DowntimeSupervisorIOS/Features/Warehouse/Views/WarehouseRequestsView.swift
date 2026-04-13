import SwiftUI

struct WarehouseRequestsView: View {
    @EnvironmentObject private var environment: AppEnvironment
    @StateObject private var viewModel = WarehouseViewModel()

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading {
                    ProgressView()
                } else if viewModel.filtered.isEmpty {
                    emptyState
                } else {
                    partsList
                }
            }
            .background(DSBackground())
            .navigationTitle("Очередь склада")
            .searchable(text: $viewModel.searchText, prompt: "Поиск деталей...")
            .task    { await viewModel.load(repository: environment.sparePartRepository) }
            .refreshable { await viewModel.load(repository: environment.sparePartRepository) }
            .overlay(successOverlay)
        }
    }

    private var emptyState: some View {
        VStack(spacing: DSSpacing.md) {
            ZStack {
                Circle()
                    .fill(DSColors.secondary.opacity(0.12))
                    .frame(width: 90, height: 90)
                Image(systemName: "shippingbox.fill")
                    .font(.system(size: 38))
                    .foregroundColor(DSColors.secondary)
            }
            Text("Нет ожидающих заявок")
                .font(DSTypography.title3)
                .foregroundColor(DSColors.onBackground)
            Text("Все детали обработаны")
                .font(DSTypography.body)
                .foregroundColor(DSColors.onSecondary)
        }
        .padding()
    }

    private var partsList: some View {
        List(viewModel.filtered) { part in
            WarehousePartRow(part: part) {
                Task {
                    await viewModel.issuePart(part, repository: environment.sparePartRepository)
                }
            }
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)
            .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16))
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
    }

    @ViewBuilder
    private var successOverlay: some View {
        if let msg = viewModel.successMessage {
            VStack {
                Spacer()
                HStack(spacing: DSSpacing.sm) {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.white)
                    Text(msg)
                        .font(DSTypography.subheadline)
                        .foregroundColor(.white)
                }
                .padding(DSSpacing.md)
                .background(DSColors.success)
                .overlay {
                    RoundedRectangle(cornerRadius: DSSpacing.CornerRadius.md, style: .continuous)
                        .stroke(Color.white.opacity(0.35), lineWidth: 1.5)
                }
                .clipShape(RoundedRectangle(cornerRadius: DSSpacing.CornerRadius.md, style: .continuous))
                .shadow(color: DSColors.success.opacity(0.30), radius: 14, x: 0, y: 8)
                .padding(.bottom, DSSpacing.xl)
                .onAppear {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                        viewModel.successMessage = nil
                    }
                }
            }
        }
    }
}

// MARK: - Warehouse Part Row

private struct WarehousePartRow: View {
    let part: SparePart
    let onIssue: () -> Void

    var body: some View {
        HStack(spacing: DSSpacing.md) {
            VStack(alignment: .leading, spacing: DSSpacing.xs) {
                Text(part.displayName)
                    .font(DSTypography.headline)
                    .foregroundColor(DSColors.onSurface)
                Text("Артикул: \(part.catalogNumber)")
                    .font(DSTypography.caption)
                    .foregroundColor(DSColors.onSecondary)
                Text("Техника: \(part.equipmentId)")
                    .font(DSTypography.caption)
                    .foregroundColor(DSColors.onTertiary)
                if part.cost > 0 {
                    Text(part.cost.currencyFormatted)
                        .font(DSTypography.caption)
                        .foregroundColor(DSColors.onTertiary)
                }
            }
            Spacer()
            Button(action: onIssue) {
                Text("Выдать")
                    .font(DSTypography.subheadline.weight(.semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, DSSpacing.md)
                    .padding(.vertical, DSSpacing.sm)
                    .background(
                        LinearGradient(
                            colors: [DSColors.success.opacity(0.95), DSColors.success],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .overlay {
                        RoundedRectangle(cornerRadius: DSSpacing.CornerRadius.sm, style: .continuous)
                            .stroke(Color.white.opacity(0.38), lineWidth: 1)
                    }
                    .clipShape(RoundedRectangle(cornerRadius: DSSpacing.CornerRadius.sm, style: .continuous))
                    .shadow(color: DSColors.success.opacity(0.25), radius: 8, x: 0, y: 4)
            }
            .buttonStyle(.plain)
        }
        .padding(DSSpacing.md)
        .glassCard(cornerRadius: DSSpacing.CornerRadius.md)
    }
}
