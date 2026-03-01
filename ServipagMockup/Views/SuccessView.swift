import SwiftUI

struct SuccessView: View {
    @EnvironmentObject private var viewModel: AppViewModel

    let receipt: PaymentReceipt

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.02, green: 0.29, blue: 0.45), Color(red: 0.01, green: 0.62, blue: 0.58)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 18) {
                Image("BrandLogo")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 76, height: 76)
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))

                Text("Pago exitoso")
                    .font(.largeTitle.bold())
                    .foregroundStyle(.white)

                VStack(spacing: 8) {
                    Text(receipt.providerName)
                        .font(.headline)
                    Text(receipt.formattedAmount)
                        .font(.title2.bold())
                    Text("Metodo: \(receipt.method.rawValue) | Pasarela: \(receipt.gateway.rawValue)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Text("Comprobante: \(receipt.receiptCode)")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                .padding(20)
                .frame(maxWidth: .infinity)
                .background(.white)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))

                Button {
                    viewModel.dismissReceipt()
                } label: {
                    Text("Volver al inicio")
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                }
                .buttonStyle(.borderedProminent)
                .tint(.white)
                .foregroundStyle(Color(red: 0.02, green: 0.50, blue: 0.40))
            }
            .padding(24)
        }
    }
}
