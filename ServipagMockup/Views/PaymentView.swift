import SwiftUI

struct PaymentView: View {
    @EnvironmentObject private var viewModel: AppViewModel
    @Environment(\.dismiss) private var dismiss

    let account: BillAccount

    @State private var selectedMethod: PaymentMethod = .creditCard
    @State private var selectedGateway: PaymentGateway = .fintoc
    @State private var amountText: String = ""

    var body: some View {
        NavigationStack {
            ZStack {
                Color(red: 0.95, green: 0.98, blue: 1.0).ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 16) {
                        summaryCard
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
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .shadow(color: .black.opacity(0.08), radius: 16, x: 0, y: 10)
    }

    private var configCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Metodo y pasarela")
                .font(.headline)

            Picker("Tipo", selection: $selectedMethod) {
                ForEach(PaymentMethod.allCases) { method in
                    Text(method.title).tag(method)
                }
            }
            .pickerStyle(.segmented)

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
                    method: selectedMethod,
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
        .tint(Color(red: 0.00, green: 0.47, blue: 0.76))
        .disabled(viewModel.isLoading)
    }

    private var currentAmount: Decimal {
        Decimal(string: amountText.replacingOccurrences(of: ",", with: "")) ?? account.amount
    }
}
