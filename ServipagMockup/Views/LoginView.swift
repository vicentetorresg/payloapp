import SwiftUI

struct LoginView: View {
    @EnvironmentObject private var viewModel: AppViewModel
    @State private var password = ""

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.02, green: 0.08, blue: 0.18), Color(red: 0.03, green: 0.30, blue: 0.58), Color(red: 0.06, green: 0.55, blue: 0.70)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            Circle()
                .fill(Color.cyan.opacity(0.26))
                .blur(radius: 130)
                .frame(width: 360, height: 360)
                .offset(x: -130, y: -320)

            Circle()
                .fill(Color.blue.opacity(0.22))
                .blur(radius: 120)
                .frame(width: 340, height: 340)
                .offset(x: 170, y: 320)

            VStack(spacing: 26) {
                VStack(alignment: .leading, spacing: 12) {
                    HStack(spacing: 12) {
                        Image("BrandLogo")
                            .resizable()
                            .interpolation(.high)
                            .scaledToFit()
                            .frame(width: 52, height: 52)
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .stroke(.white.opacity(0.2), lineWidth: 1)
                            )

                        VStack(alignment: .leading, spacing: 4) {
                            Text("Servipag Next")
                                .font(.system(size: 32, weight: .bold, design: .rounded))
                                .foregroundStyle(.white)
                            Text("Recaudacion digital para la nueva banca")
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(.white.opacity(0.88))
                        }
                    }

                    Text("Paga servicios en segundos con una experiencia premium.")
                        .font(.headline)
                        .foregroundStyle(.white.opacity(0.94))
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                VStack(spacing: 16) {
                    if viewModel.biometricsAvailable {
                        Button {
                            Task { await viewModel.loginWithBiometrics() }
                        } label: {
                            Label("Ingresar con Face ID", systemImage: "faceid")
                                .font(.headline)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(Color.cyan)
                        .foregroundStyle(Color.black.opacity(0.9))
                    }

                    SecureField("Clave", text: $password)
                        .textContentType(.password)
                        .font(.body.weight(.medium))
                        .padding(14)
                        .background(.white.opacity(0.10))
                        .overlay(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .stroke(.white.opacity(0.2), lineWidth: 1)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .foregroundStyle(.white)

                    Button {
                        viewModel.loginWithPassword(password)
                    } label: {
                        Text("Ingresar con clave")
                            .fontWeight(.semibold)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                    }
                    .buttonStyle(.bordered)
                    .tint(.white.opacity(0.85))
                    .foregroundStyle(.white)

                    if let error = viewModel.authError {
                        Text(error)
                            .font(.footnote.weight(.medium))
                            .foregroundStyle(.red)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                .padding(22)
                .background(.ultraThinMaterial)
                .background(
                    LinearGradient(
                        colors: [Color.white.opacity(0.09), Color.white.opacity(0.04)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .stroke(.white.opacity(0.20), lineWidth: 1)
                )
                .shadow(color: .black.opacity(0.28), radius: 34, x: 0, y: 24)

                Text("Demo: usa clave 1234 o Face ID")
                    .font(.footnote)
                    .foregroundStyle(.white.opacity(0.88))
            }
            .padding(24)

            if viewModel.isLoading {
                ZStack {
                    Color.black.opacity(0.28).ignoresSafeArea()
                    ProgressView().tint(.white)
                }
            }
        }
    }
}
