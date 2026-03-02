import SwiftUI

struct AddAccountView: View {
    @Environment(\.dismiss) private var dismiss

    private let availableProviders: [String] = [
        "Aguas Andinas",
        "Claro",
        "CGE",
        "DirecTV",
        "Enel",
        "Entel",
        "Lipigas",
        "MetroGAS",
        "Movistar",
        "Mundo Pacifico",
        "TAG",
        "VTR",
        "WOM"
    ]

    @State private var providerName: String = "Enel"
    @State private var accountNumber: String = ""
    @State private var amountText: String = ""
    @State private var dueDate: Date = Calendar.current.date(byAdding: .day, value: 7, to: Date()) ?? Date()
    @State private var category: String = "Servicios"

    let onAdd: (BillAccount) -> Void

    var body: some View {
        NavigationStack {
            Form {
                Section("Proveedor") {
                    Picker("Comercio", selection: $providerName) {
                        ForEach(availableProviders, id: \.self) { provider in
                            Text(provider).tag(provider)
                        }
                    }
                    .pickerStyle(.menu)

                    TextField("Numero de cuenta", text: $accountNumber)
                }

                Section("Detalle") {
                    TextField("Monto (CLP)", text: $amountText)
                        .keyboardType(.numberPad)
                    DatePicker("Vencimiento", selection: $dueDate, displayedComponents: .date)
                    TextField("Categoria", text: $category)
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color(red: 0.95, green: 0.98, blue: 1.0))
            .navigationTitle("Agregar cuenta")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancelar") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Agregar") { add() }
                        .disabled(!canAdd)
                }
            }
        }
    }

    private var canAdd: Bool {
        !providerName.trimmingCharacters(in: .whitespaces).isEmpty &&
        !accountNumber.trimmingCharacters(in: .whitespaces).isEmpty &&
        (Decimal(string: amountText.replacingOccurrences(of: ",", with: "")) ?? 0) > 0
    }

    private func add() {
        let amount = Decimal(string: amountText.replacingOccurrences(of: ",", with: "")) ?? 0
        let account = BillAccount(
            providerName: providerName,
            accountNumber: accountNumber,
            dueDate: dueDate,
            amount: amount,
            category: category
        )
        onAdd(account)
        dismiss()
    }
}
