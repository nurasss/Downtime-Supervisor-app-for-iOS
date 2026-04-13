import SwiftUI

struct AnalyticsView: View {
    @EnvironmentObject private var environment: AppEnvironment
    @StateObject private var viewModel = AnalyticsViewModel()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: DSSpacing.lg) {
                    if viewModel.isLoading {
                        ProgressView().frame(maxWidth: .infinity).padding(.top, DSSpacing.xxl)
                    } else if let r = viewModel.result {
                        kpiGrid(result: r)
                        availabilitySection(result: r)
                        downtimeDistributionSection
                    } else {
                        emptyState
                    }
                }
                .padding(DSSpacing.md)
            }
            .background(DSBackground())
            .navigationTitle("Аналитика")
            .task {
                await viewModel.load(
                    workOrderRepo: environment.workOrderRepository,
                    sparePartRepo: environment.sparePartRepository
                )
            }
            .refreshable {
                await viewModel.load(
                    workOrderRepo: environment.workOrderRepository,
                    sparePartRepo: environment.sparePartRepository
                )
            }
        }
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: DSSpacing.md) {
            Image(systemName: "chart.bar.xaxis")
                .font(.system(size: 48))
                .foregroundColor(DSColors.onTertiary)
            Text("Данные пока недоступны")
                .font(DSTypography.body)
                .foregroundColor(DSColors.onSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, DSSpacing.xxl)
    }

    // MARK: - KPI Grid

    @ViewBuilder
    private func kpiGrid(result: AnalyticsResult) -> some View {
        VStack(alignment: .leading, spacing: DSSpacing.sm) {
            SectionHeader(title: "Ключевые показатели")
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: DSSpacing.sm) {
                KPICard(
                    title: "MTBF",
                    value: String(format: "%.1f ч", result.mtbf),
                    subtitle: "Среднее время между отказами",
                    color: DSColors.primary,
                    icon: "clock.arrow.2.circlepath"
                )
                KPICard(
                    title: "MTTR",
                    value: String(format: "%.1f ч", result.mttr),
                    subtitle: "Среднее время ремонта",
                    color: DSColors.warning,
                    icon: "wrench.adjustable.fill"
                )
                KPICard(
                    title: "КТГ",
                    value: result.ktg.percentFormatted,
                    subtitle: "Коэффициент технической готовности",
                    color: result.ktg >= 0.85 ? DSColors.success : DSColors.error,
                    icon: "gauge.with.dots.needle.67percent"
                )
                KPICard(
                    title: "ТСО",
                    value: result.tco.currencyFormatted,
                    subtitle: "Полная стоимость владения",
                    color: DSColors.secondary,
                    icon: "banknote.fill"
                )
            }
        }
    }

    // MARK: - Availability

    @ViewBuilder
    private func availabilitySection(result: AnalyticsResult) -> some View {
        VStack(alignment: .leading, spacing: DSSpacing.sm) {
            SectionHeader(title: "Доступность парка")
            Card {
                VStack(alignment: .leading, spacing: DSSpacing.md) {
                    HStack {
                        VStack(alignment: .leading, spacing: DSSpacing.xs) {
                            Text(result.availability.percentFormatted)
                                .font(DSTypography.largeTitle)
                                .foregroundColor(availabilityColor(result.availability))
                            Text("Готовность парка")
                                .font(DSTypography.subheadline)
                                .foregroundColor(DSColors.onSecondary)
                        }
                        Spacer()
                        ZStack {
                            Circle()
                                .fill(availabilityColor(result.availability).opacity(0.12))
                                .frame(width: 52, height: 52)
                            Image(systemName: "chart.bar.fill")
                                .font(.title2)
                                .foregroundColor(availabilityColor(result.availability))
                        }
                    }
                    ProgressView(value: result.availability)
                        .tint(availabilityColor(result.availability))
                        .scaleEffect(x: 1, y: 2)
                    HStack {
                        Text("Цель: 85%")
                        Spacer()
                        Text("Отказов: \(viewModel.failureCount)")
                    }
                    .font(DSTypography.caption)
                    .foregroundColor(DSColors.onTertiary)
                }
            }
        }
    }

    private func availabilityColor(_ v: Double) -> Color {
        v >= 0.85 ? DSColors.success : (v >= 0.70 ? DSColors.warning : DSColors.error)
    }

    // MARK: - Downtime Distribution

    private var downtimeDistributionSection: some View {
        VStack(alignment: .leading, spacing: DSSpacing.sm) {
            SectionHeader(title: "Заявки по статусам")
            Card {
                VStack(spacing: DSSpacing.sm) {
                    ForEach(viewModel.downtimeByStatus, id: \.0) { (label, count) in
                        HStack {
                            Text(label)
                                .font(DSTypography.subheadline)
                                .foregroundColor(DSColors.onSurface)
                            Spacer()
                            Text("\(count)")
                                .font(DSTypography.headline)
                                .foregroundColor(DSColors.primary)
                        }
                        if label != viewModel.downtimeByStatus.last?.0 {
                            Divider()
                        }
                    }
                }
            }
        }
    }
}
