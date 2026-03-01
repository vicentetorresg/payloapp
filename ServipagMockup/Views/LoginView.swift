import SwiftUI

struct LoginView: View {
    @EnvironmentObject private var viewModel: AppViewModel
    @State private var password = ""

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.01, green: 0.07, blue: 0.16), Color(red: 0.00, green: 0.30, blue: 0.46), Color(red: 0.00, green: 0.58, blue: 0.60)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            Circle()
                .fill(Color(red: 0.16, green: 0.98, blue: 0.86).opacity(0.24))
                .blur(radius: 130)
                .frame(width: 340, height: 340)
                .offset(x: -140, y: -310)

            Circle()
                .fill(Color(red: 0.12, green: 0.64, blue: 1.0).opacity(0.22))
                .blur(radius: 130)
                .frame(width: 370, height: 370)
                .offset(x: 170, y: 300)

            VStack(spacing: 24) {
                VStack(alignment: .leading, spacing: 10) {
                    HStack(spacing: 12) {
                        BrandLogoView(size: 56, cornerRadius: 14)
                            .overlay(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .stroke(.white.opacity(0.22), lineWidth: 1)
                            )

                        VStack(alignment: .leading, spacing: 3) {
                            Text("Paylo")
                                .font(.system(size: 34, weight: .bold, design: .rounded))
                                .foregroundStyle(.white)
                            Text("Fintech para pagar todo desde una sola app")
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(.white.opacity(0.85))
                        }
                    }

                    Text("Tu cuenta, tus medios de pago, y rewards en cada transaccion.")
                        .font(.headline)
                        .foregroundStyle(.white.opacity(0.95))
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                VStack(spacing: 14) {
                    if viewModel.biometricsAvailable {
                        Button {
                            Task { await viewModel.loginWithBiometrics() }
                        } label: {
                            Label("Entrar con Face ID", systemImage: "faceid")
                                .font(.headline)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(Color(red: 0.20, green: 0.98, blue: 0.84))
                        .foregroundStyle(Color.black.opacity(0.88))
                    }

                    SecureField("Clave", text: $password)
                        .textContentType(.password)
                        .padding(14)
                        .background(.white.opacity(0.12))
                        .overlay(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .stroke(.white.opacity(0.22), lineWidth: 1)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .foregroundStyle(.white)

                    Button {
                        viewModel.loginWithPassword(password)
                    } label: {
                        Text("Entrar con clave")
                            .fontWeight(.semibold)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                    }
                    .buttonStyle(.bordered)
                    .tint(.white.opacity(0.9))
                    .foregroundStyle(.white)

                    if let error = viewModel.authError {
                        Text(error)
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(.red)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                .padding(22)
                .background(.ultraThinMaterial)
                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .stroke(.white.opacity(0.18), lineWidth: 1)
                )

                Text("Demo: usa clave 1234 o Face ID")
                    .font(.footnote)
                    .foregroundStyle(.white.opacity(0.9))
            }
            .padding(24)

            if viewModel.isLoading {
                ZStack {
                    Color.black.opacity(0.25).ignoresSafeArea()
                    ProgressView().tint(.white)
                }
            }
        }
    }
}
