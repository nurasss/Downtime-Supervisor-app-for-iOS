import SwiftUI

struct WorkOrdersView: View {
    @EnvironmentObject private var environment: AppEnvironment
    @StateObject private var viewModel = WorkOrdersViewModel()

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Status filter chips
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: DSSpacing.sm) {
                        FilterChip(title: "Все", isSelected: viewModel.selectedStatus == nil) {
                            viewModel.selectedStatus = nil
                        }
                        ForEach(WorkOrderStatus.allCases, id: \.self) { status in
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
                        Image(systemName: "doc.text")
                            .font(.system(size: 48))
                            .foregroundColor(DSColors.onTertiary)
                        Text("Заявки не найдены")
                            .font(DSTypography.body)
                            .foregroundColor(DSColors.onSecondary)
                    }
                    Spacer()
                } else {
                    List(viewModel.filtered) { wo in
                        NavigationLink(destination: WorkOrderDetailView(workOrder: wo)) {
                            WorkOrderRow(workOrder: wo)
                        }
                        .listRowBackground(Color.clear)
                        .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16))
                        .listRowSeparator(.hidden)
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                }
            }
            .background(DSBackground())
            .navigationTitle("Заявки")
            .searchable(text: $viewModel.searchText, prompt: "Поиск заявок...")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    NavigationLink(destination: CreateWorkOrderView()) {
                        Image(systemName: "plus")
                    }
                }
            }
            .task    { await viewModel.load(repository: environment.workOrderRepository) }
            .refreshable { await viewModel.load(repository: environment.workOrderRepository) }
        }
    }
}
