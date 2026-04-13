import SwiftUI

struct MechanicWorkOrdersView: View {
    @EnvironmentObject private var environment: AppEnvironment
    @StateObject private var viewModel = MechanicViewModel()
    let employee: Employee

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading {
                    ProgressView()
                } else if viewModel.activeWorkOrders.isEmpty {
                    emptyState
                } else {
                    workOrderList
                }
            }
            .background(DSBackground())
            .navigationTitle("Рабочее место механика")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        viewModel.showRequestSheet = true
                    } label: {
                        Label("Запросить деталь", systemImage: "plus.circle")
                    }
                }
            }
            .sheet(isPresented: $viewModel.showRequestSheet) {
                SparePartRequestView(viewModel: viewModel)
            }
            .task {
                await viewModel.load(
                    workOrderRepo: environment.workOrderRepository,
                    equipmentRepo: environment.equipmentRepository
                )
            }
            .overlay(successOverlay)
        }
    }

    private var emptyState: some View {
        VStack(spacing: DSSpacing.md) {
            ZStack {
                Circle()
                    .fill(DSColors.success.opacity(0.12))
                    .frame(width: 90, height: 90)
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 44))
                    .foregroundColor(DSColors.success)
            }
            Text("Нет активных заявок")
                .font(DSTypography.title3)
                .foregroundColor(DSColors.onBackground)
            Text("Сейчас вмешательство не требуется.")
                .font(DSTypography.body)
                .foregroundColor(DSColors.onSecondary)
                .multilineTextAlignment(.center)
        }
        .padding()
    }

    private var workOrderList: some View {
        List(viewModel.activeWorkOrders) { wo in
            NavigationLink(destination: WorkOrderDetailView(workOrder: wo)) {
                WorkOrderRow(workOrder: wo)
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
                        .stroke(Color.white.opacity(0.38), lineWidth: 1.5)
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
