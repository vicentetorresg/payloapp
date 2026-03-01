import SwiftUI

struct PaymentView: View {
    @EnvironmentObject private var viewModel: AppViewModel
    @Environment(\.dismiss) private var dismiss

    let account: BillAccount

    @State private var selectedGateway: PaymentGateway = .fintoc
    @State private var amountText: String = ""
    @State private var selectedInstrumentID: UUID?

    var body: some View {
        NavigationStack {
            ZStack {
                Color(red: 0.95, green: 0.99, blue: 0.98).ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 16) {
                        summaryCard
                        instrumentCard
                        configCard
                        payButton
                    }
                    .padding(20)
                }
            }
            .navigationTitle("Pagar cuenta")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cerrar") { dismiss() }
                }
            }
            .onAppear {
                amountText = NSDecimalNumber(decimal: account.amount).stringValue
                selectedInstrumentID = viewModel.defaultInstrument?.id
            }
        }
    }

    private var summaryCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(account.providerName)
                .font(.title3.bold())
            Text("Cuenta: \(account.accountNumber)")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Divider()
            HStack {
                Text("Monto")
                    .font(.subheadline.weight(.medium))
                Spacer()
                Text(account.formattedAmount)
                    .font(.title3.bold())
                    .foregroundStyle(Color(red: 0.00, green: 0.42, blue: 0.70))
            }
        }
        .padding(18)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .shadow(color: .black.opacity(0.08), radius: 16, x: 0, y: 10)
    }

    private var instrumentCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Medio de pago")
                .font(.headline)

            if viewModel.paymentInstruments.isEmpty {
                Text("No tienes medios de pago. Agrega uno en Mi cuenta.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            } else {
                Picker("Medio", selection: $selectedInstrumentID) {
                    ForEach(viewModel.paymentInstruments) { instrument in
                        Text("\(instrument.alias) · \(instrument.maskedNumber)")
                            .tag(Optional(instrument.id))
                    }
                }
            }

            if let instrument = selectedInstrument {
                Text("Tipo: \(instrument.kind.title) | Marca: \(instrument.provider)")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(18)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .shadow(color: .black.opacity(0.08), radius: 16, x: 0, y: 10)
    }

    private var configCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Configuracion")
                .font(.headline)

            Picker("Pasarela", selection: $selectedGateway) {
                ForEach(PaymentGateway.allCases) { gateway in
                    Text(gateway.rawValue).tag(gateway)
                }
            }

            TextField("Monto a pagar", text: $amountText)
                .keyboardType(.numberPad)
                .padding(12)
                .background(Color(red: 0.95, green: 0.98, blue: 1.0))
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

            if let error = viewModel.paymentError {
                Text(error)
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(.red)
            }
        }
        .padding(18)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .shadow(color: .black.opacity(0.08), radius: 16, x: 0, y: 10)
    }

    private var payButton: some View {
        Button {
            Task {
                await viewModel.processPayment(
                    account: account,
                    amount: currentAmount,
                    method: selectedInstrument?.kind.paymentMethod ?? .creditCard,
                    gateway: selectedGateway
                )
            }
        } label: {
            if viewModel.isLoading {
                ProgressView()
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
            } else {
                Label("Confirmar pago", systemImage: "checkmark.circle.fill")
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
            }
        }
        .buttonStyle(.borderedProminent)
        .tint(Color(red: 0.00, green: 0.54, blue: 0.61))
        .disabled(viewModel.isLoading || selectedInstrument == nil)
    }

    private var selectedInstrument: PaymentInstrument? {
        guard let selectedInstrumentID else { return nil }
        return viewModel.paymentInstruments.first(where: { $0.id == selectedInstrumentID })
    }

    private var currentAmount: Decimal {
        Decimal(string: amountText.replacingOccurrences(of: ",", with: "")) ?? account.amount
    }
}
