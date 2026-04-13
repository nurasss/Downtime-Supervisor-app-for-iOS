import SwiftUI

struct SparePartRequestView: View {
    @EnvironmentObject private var environment: AppEnvironment
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var viewModel: MechanicViewModel

    var body: some View {
        NavigationStack {
            Form {
                Section("Техника") {
                    Picker("Выберите технику", selection: $viewModel.requestEquipmentId) {
                        Text("Выбрать...").tag("")
                        ForEach(viewModel.allEquipment) { eq in
                            Text(eq.name).tag(eq.id)
                        }
                    }
                    .pickerStyle(.navigationLink)
                }

                Section("Деталь") {
                    TextField("Каталожный номер", text: $viewModel.requestCatalogNumber)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.characters)
                    TextField("Название детали", text: $viewModel.requestPartName)
                }

                Section("Параметры") {
                    HStack {
                        Text("Плановый ресурс (ч)")
                        Spacer()
                        TextField("0", text: $viewModel.requestLifeSpanText)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 80)
                    }
                    HStack {
                        Text("Стоимость за единицу (₽)")
                        Spacer()
                        TextField("0", text: $viewModel.requestCostText)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 80)
                    }
                }

                if let error = viewModel.errorMessage {
                    Section {
                        AlertBanner(message: error, color: DSColors.error)
                            .listRowBackground(Color.clear)
                    }
                }

                Section {
                    PrimaryButton("Запросить деталь", isLoading: viewModel.isSubmittingRequest) {
                        Task {
                            await viewModel.submitPartRequest(
                                repository: environment.sparePartRepository
                            )
                        }
                    }
                    .listRowBackground(Color.clear)
                    .listRowInsets(.init())
                }
            }
            .navigationTitle("Запрос детали")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Отмена") { dismiss() }
                }
            }
        }
    }
}
