import SwiftUI

struct EquipmentListView: View {
    @EnvironmentObject private var environment: AppEnvironment
    @StateObject private var viewModel = EquipmentListViewModel()

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading {
                    ProgressView()
                } else {
                    List {
                        // Type filter chips
                        if !viewModel.availableTypes.isEmpty {
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: DSSpacing.sm) {
                                    FilterChip(title: "Все", isSelected: viewModel.selectedType == nil) {
                                        viewModel.selectedType = nil
                                    }
                                    ForEach(viewModel.availableTypes, id: \.self) { type in
                                        FilterChip(title: type, isSelected: viewModel.selectedType == type) {
                                            viewModel.selectedType = type == viewModel.selectedType ? nil : type
                                        }
                                    }
                                }
                                .padding(.vertical, DSSpacing.xs)
                            }
                            .listRowBackground(Color.clear)
                            .listRowInsets(.init())
                        }

                        ForEach(viewModel.filtered) { equipment in
                            NavigationLink(destination: EquipmentDetailView(equipment: equipment)) {
                                EquipmentRow(equipment: equipment)
                            }
                            .listRowBackground(Color.clear)
                        }
                    }
                    .listStyle(.insetGrouped)
                    .scrollContentBackground(.hidden)
                }
            }
            .background(DSBackground())
            .navigationTitle("Техника")
            .searchable(text: $viewModel.searchText, prompt: "Поиск техники...")
            .task    { await viewModel.load(repository: environment.equipmentRepository) }
            .refreshable { await viewModel.load(repository: environment.equipmentRepository) }
        }
    }
}

// MARK: - Equipment Row

struct EquipmentRow: View {
    let equipment: Equipment

    var body: some View {
        VStack(alignment: .leading, spacing: DSSpacing.sm) {
            HStack {
                VStack(alignment: .leading, spacing: DSSpacing.xs) {
                    Text(equipment.name)
                        .font(DSTypography.headline)
                        .foregroundColor(DSColors.onSurface)
                    Text(equipment.type)
                        .font(DSTypography.subheadline)
                        .foregroundColor(DSColors.onSecondary)
                }
                Spacer()
                if equipment.hasCriticalMaintenance {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundColor(DSColors.error)
                }
            }

            // Counter chips with Russian abbreviations
            HStack(spacing: DSSpacing.sm) {
                CounterChip(label: "ДВС",  value: equipment.iceCounter,        threshold: 250)
                CounterChip(label: "ДРФ",  value: equipment.drifterCounter,    threshold: 400)
                CounterChip(label: "КМП",  value: equipment.compressorCounter, threshold: 1000)
            }
        }
        .padding(.vertical, DSSpacing.xs)
    }
}

// MARK: - Counter Chip

struct CounterChip: View {
    let label: String
    let value: Double
    let threshold: Double

    private var isOverdue: Bool { value >= threshold }
    private var color: Color { isOverdue ? DSColors.error : DSColors.onTertiary }

    var body: some View {
        HStack(spacing: 3) {
            Text(label)
                .font(DSTypography.caption2.weight(.bold))
            Text(String(format: "%.0f", value))
                .font(DSTypography.caption2)
        }
        .foregroundColor(color)
        .padding(.horizontal, DSSpacing.sm)
        .padding(.vertical, 3)
        .background(color.opacity(0.12))
        .overlay { Capsule().stroke(color.opacity(0.20), lineWidth: 1) }
        .clipShape(Capsule())
    }
}

// MARK: - Filter Chip

struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(DSTypography.caption.weight(.semibold))
                .foregroundColor(isSelected ? .white : DSColors.primary)
                .padding(.horizontal, DSSpacing.md)
                .padding(.vertical, DSSpacing.xs)
                .background {
                    if isSelected {
                        Capsule()
                            .fill(
                                LinearGradient(
                                    colors: [DSColors.primaryLight.opacity(0.90), DSColors.primary],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                    } else {
                        Capsule().fill(.ultraThinMaterial)
                    }
                }
                .overlay {
                    Capsule().stroke(
                        isSelected ? Color.white.opacity(0.40) : DSColors.primary.opacity(0.22),
                        lineWidth: 1
                    )
                }
                .clipShape(Capsule())
                .shadow(
                    color: isSelected ? DSColors.primary.opacity(0.20) : .clear,
                    radius: 6, x: 0, y: 3
                )
        }
    }
}
