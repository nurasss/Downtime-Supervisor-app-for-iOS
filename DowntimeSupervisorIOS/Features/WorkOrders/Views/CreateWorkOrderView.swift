import SwiftUI

struct CreateWorkOrderView: View {
    @EnvironmentObject private var environment: AppEnvironment
    @EnvironmentObject private var sessionStore: SessionStore
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = CreateWorkOrderViewModel()

    var preselectedEquipment: Equipment?

    var body: some View {
        NavigationStack {
            Form {
                // Equipment Picker
                Section("Техника") {
                    if viewModel.isLoading {
                        ProgressView()
                    } else {
                        Picker("Выберите технику", selection: $viewModel.selectedEquipmentId) {
                            Text("Выбрать...").tag("")
                            ForEach(viewModel.allEquipment) { eq in
                                Text(eq.name).tag(eq.id)
                            }
                        }
                        .pickerStyle(.navigationLink)
                        .onChange(of: viewModel.selectedEquipmentId) { _, newId in
                            if let eq = viewModel.allEquipment.first(where: { $0.id == newId }) {
                                viewModel.preselect(eq)
                            }
                        }
                    }
                }

                // Description
                Section("Описание неисправности") {
                    TextField("Опишите неисправность...", text: $viewModel.description, axis: .vertical)
                        .lineLimit(3...6)
                }

                // Counter Inputs
                Section(header: counterSectionHeader) {
                    counterField(label: "Часы ДВС",         text: $viewModel.iceHoursText,
                                 current: viewModel.selectedEquipment?.iceCounter)
                    counterField(label: "Часы дрифтера",    text: $viewModel.drifterHoursText,
                                 current: viewModel.selectedEquipment?.drifterCounter)
                    counterField(label: "Часы компрессора", text: $viewModel.compressorHoursText,
                                 current: viewModel.selectedEquipment?.compressorCounter)
                }

                // Error
                if let error = viewModel.errorMessage {
                    Section {
                        AlertBanner(message: error, color: DSColors.error)
                            .listRowBackground(Color.clear)
                    }
                }

                // Submit
                Section {
                    PrimaryButton("Открыть заявку", isLoading: viewModel.isSaving) {
                        Task {
                            await viewModel.submit(
                                dispatcherId: sessionStore.currentEmployee?.id ?? "dispatch",
                                equipmentRepo: environment.equipmentRepository,
                                workOrderRepo: environment.workOrderRepository
                            )
                        }
                    }
                    .listRowBackground(Color.clear)
                    .listRowInsets(.init())
                }
            }
            .navigationTitle("Новая заявка")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Отмена") { dismiss() }
                }
            }
            .task {
                await viewModel.loadEquipment(repository: environment.equipmentRepository)
                if let eq = preselectedEquipment {
                    viewModel.preselect(eq)
                }
            }
            .onChange(of: viewModel.didSaveSuccessfully) { _, success in
                if success { dismiss() }
            }
        }
    }

    // MARK: - Counter Section Header

    private var counterSectionHeader: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("Счётчики наработки")
            Text("Новые значения не могут быть ниже текущих")
                .font(.caption2)
                .foregroundColor(DSColors.onTertiary)
        }
    }

    // MARK: - Counter Field

    @ViewBuilder
    private func counterField(label: String, text: Binding<String>, current: Double?) -> some View {
        HStack {
            Text(label)
            Spacer()
            if let current {
                Text("сейчас: \(Int(current))")
                    .font(DSTypography.caption)
                    .foregroundColor(DSColors.onTertiary)
            }
            TextField("0", text: text)
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.trailing)
                .frame(width: 80)
        }
    }
}
