import SwiftUI

struct MyAccountView: View {
    @EnvironmentObject private var viewModel: AppViewModel
    @State private var showAddPaymentMethod = false

    let onGoHome: () -> Void

    private let rafflePrizes = [
        "2 viajes all inclusive a Brasil",
        "1 auto urbano 0km",
        "10 giftcards de $250.000"
    ]

    init(onGoHome: @escaping () -> Void = {}) {
        self.onGoHome = onGoHome
    }

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    colors: [Color(red: 0.96, green: 0.99, blue: 1.0), Color(red: 0.92, green: 0.98, blue: 0.97)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 14) {
                        profileCard
                        paymentMethodsCard
                        rewardsCard
                    }
                    .padding(20)
                }
            }
            .navigationTitle("Mi cuenta")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Inicio") {
                        onGoHome()
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Salir") {
                        viewModel.logout()
                    }
                }
            }
            .sheet(isPresented: $showAddPaymentMethod) {
                AddPaymentMethodView { method in
                    viewModel.addPaymentInstrument(method)
                }
            }
        }
    }

    private var profileCard: some View {
        HStack(spacing: 12) {
            BrandLogoView(size: 54, cornerRadius: 14)

            VStack(alignment: .leading, spacing: 4) {
                Text("Paylo")
                    .font(.title3.bold())
                Text("Tu billetera para pagar cuentas")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer()
        }
        .padding(16)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .shadow(color: .black.opacity(0.07), radius: 14, x: 0, y: 8)
    }

    private var paymentMethodsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Medios de pago")
                    .font(.headline)
                Spacer()
                Button {
                    showAddPaymentMethod = true
                } label: {
                    Label("Agregar", systemImage: "plus.circle.fill")
                        .font(.subheadline.weight(.semibold))
                }
            }

            ForEach(viewModel.paymentInstruments) { instrument in
                HStack(spacing: 10) {
                    Image(systemName: instrument.kind == .credit ? "creditcard.fill" : "banknote.fill")
                        .foregroundStyle(Color(red: 0.00, green: 0.45, blue: 0.72))

                    VStack(alignment: .leading, spacing: 2) {
                        Text(instrument.alias)
                            .font(.subheadline.weight(.semibold))
                        Text("\(instrument.provider) · \(instrument.maskedNumber)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    Spacer()

                    if instrument.isDefault {
                        Text("Predeterminado")
                            .font(.caption2.weight(.bold))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color(red: 0.84, green: 0.98, blue: 0.94))
                            .foregroundStyle(Color(red: 0.00, green: 0.48, blue: 0.34))
                            .clipShape(Capsule())
                    } else {
                        Button("Usar") {
                            viewModel.setDefaultInstrument(instrument)
                        }
                        .font(.caption.weight(.semibold))
                    }
                }
                .padding(10)
                .background(Color.white.opacity(0.65))
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
        }
        .padding(16)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .shadow(color: .black.opacity(0.07), radius: 14, x: 0, y: 8)
    }

    private var rewardsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Paylo Rewards")
                .font(.headline)

            HStack {
                stat(title: "Tickets", value: "\(viewModel.rewards.tickets)")
                stat(title: "Pagos", value: "\(viewModel.rewards.completedPayments)")
                stat(title: "Acumulado", value: formatCLP(viewModel.rewards.totalPaid))
            }

            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("Proximo sorteo")
                        .font(.subheadline.weight(.medium))
                    Spacer()
                    Text("\(viewModel.rewards.tickets)/\(viewModel.rewards.nextDrawTarget)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                ProgressView(value: viewModel.rewards.progressToDraw)
                    .tint(Color(red: 0.00, green: 0.56, blue: 0.67))
            }

            if let rewardEvent = viewModel.latestRewardEvent {
                Text(rewardEvent.message)
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Color(red: 0.02, green: 0.46, blue: 0.60))
            }

            VStack(alignment: .leading, spacing: 5) {
                Text("Premios del sorteo")
                    .font(.subheadline.bold())
                ForEach(rafflePrizes, id: \.self) { prize in
                    Label(prize, systemImage: "sparkles")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(16)
        .background(
            LinearGradient(
                colors: [Color(red: 0.93, green: 0.99, blue: 1.0), Color.white],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(Color(red: 0.77, green: 0.92, blue: 0.95), lineWidth: 1)
        )
    }

    private func stat(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.subheadline.bold())
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func formatCLP(_ amount: Decimal) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "CLP"
        formatter.maximumFractionDigits = 0
        return formatter.string(from: amount as NSDecimalNumber) ?? "$0"
    }
}
