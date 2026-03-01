import SwiftUI

struct AddPaymentMethodView: View {
    @Environment(\.dismiss) private var dismiss

    @State private var alias = ""
    @State private var provider = "Visa"
    @State private var last4 = ""
    @State private var kind: PaymentInstrumentKind = .credit
    @State private var setAsDefault = true

    let providers = ["Visa", "Mastercard", "Amex"]
    let onAdd: (PaymentInstrument) -> Void

    var body: some View {
        NavigationStack {
            Form {
                Section("Nuevo medio de pago") {
                    TextField("Alias", text: $alias)
                    Picker("Marca", selection: $provider) {
                        ForEach(providers, id: \.self) { brand in
                            Text(brand).tag(brand)
                        }
                    }
                    TextField("Ultimos 4 digitos", text: $last4)
                        .keyboardType(.numberPad)
                    Picker("Tipo", selection: $kind) {
                        ForEach(PaymentInstrumentKind.allCases) { item in
                            Text(item.title).tag(item)
                        }
                    }
                    Toggle("Usar como predeterminado", isOn: $setAsDefault)
                }
            }
            .navigationTitle("Agregar medio")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancelar") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Guardar") {
                        onAdd(
                            PaymentInstrument(
                                alias: alias,
                                provider: provider,
                                last4: last4,
                                kind: kind,
                                isDefault: setAsDefault
                            )
                        )
                        dismiss()
                    }
                    .disabled(!isValid)
                }
            }
        }
    }

    private var isValid: Bool {
        let cleanAlias = alias.trimmingCharacters(in: .whitespacesAndNewlines)
        return !cleanAlias.isEmpty && last4.count >= 4
    }
}
