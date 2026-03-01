import SwiftUI

struct DashboardView: View {
    @EnvironmentObject private var viewModel: AppViewModel
    @State private var selectedAccounts: Set<BillAccount> = []
    @State private var showAddAccount = false

    var body: some View {
        NavigationStack {
            ZStack {
                Color(red: 0.95, green: 0.98, blue: 1.0).ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 16) {
                        header

                        HStack {
                            Text("Cuentas por pagar")
                                .font(.title3.bold())
                            Spacer()
                            if !viewModel.accounts.isEmpty {
                                Button(selectedAll ? "Quitar todo" : "Seleccionar todo") {
                                    if selectedAll {
                                        selectedAccounts.removeAll()
                                    } else {
                                        selectedAccounts = Set(viewModel.accounts)
                                    }
                                }
                                .font(.caption.weight(.semibold))
                            }
                        }
                        .padding(.horizontal, 20)

                        VStack(spacing: 12) {
                            ForEach(viewModel.accounts) { account in
                                AccountCardView(
                                    account: account,
                                    isSelected: selectedAccounts.contains(account),
                                    onToggleSelect: { toggleSelection(for: account) },
                                    onPay: { viewModel.selectedAccount = account }
                                )
                            }
                        }
                        .padding(.horizontal, 20)

                        if let error = viewModel.paymentError {
                            Text(error)
                                .font(.footnote.weight(.medium))
                                .foregroundStyle(.red)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.horizontal, 24)
                        }
                    }
                    .padding(.top, 8)
                    .padding(.bottom, 96)
                }
            }
            .navigationTitle("Inicio")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        showAddAccount = true
                    } label: {
                        Label("Agregar", systemImage: "plus.circle.fill")
                    }
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Button("Salir") { viewModel.logout() }
                }
            }
            .sheet(isPresented: $showAddAccount) {
                AddAccountView { newAccount in
                    viewModel.accounts.append(newAccount)
                }
            }
            .safeAreaInset(edge: .bottom) {
                bottomBar
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 12) {
                Image("BrandLogo")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 46, height: 46)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                VStack(alignment: .leading, spacing: 4) {
                    Text("Servipag Next")
                        .font(.title2.bold())
                        .foregroundStyle(.white)
                    Text("Cobros inteligentes para comercio digital")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.9))
                }
                Spacer()
            }

            HStack(spacing: 10) {
                metric(title: "Cuentas", value: "\(viewModel.accounts.count)")
                metric(title: "Pendiente", value: totalAmount)
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            LinearGradient(
                colors: [Color(red: 0.02, green: 0.24, blue: 0.48), Color(red: 0.00, green: 0.47, blue: 0.76), Color(red: 0.00, green: 0.72, blue: 0.74)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .shadow(color: .black.opacity(0.2), radius: 22, x: 0, y: 12)
        .padding(.horizontal, 20)
    }

    private var bottomBar: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Seleccionadas")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(selectedTotalFormatted)
                    .font(.title3.bold())
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Button {
                Task {
                    await viewModel.processBulkPayment(
                        accounts: Array(selectedAccounts),
                        method: .creditCard,
                        gateway: .fintoc
                    )
                    selectedAccounts.removeAll()
                }
            } label: {
                if viewModel.isLoading {
                    ProgressView()
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                } else {
                    Label("Pagar seleccionadas", systemImage: "bolt.fill")
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                }
            }
            .buttonStyle(.borderedProminent)
            .tint(Color(red: 0.00, green: 0.47, blue: 0.76))
            .disabled(selectedAccounts.isEmpty || viewModel.isLoading)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(.ultraThinMaterial)
        .overlay(Divider(), alignment: .top)
    }

    private func metric(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.white.opacity(0.82))
            Text(value)
                .font(.headline)
                .foregroundStyle(.white)
        }
        .padding(.vertical, 10)
        .padding(.horizontal, 14)
        .background(.white.opacity(0.18))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private var selectedAll: Bool {
        !viewModel.accounts.isEmpty && selectedAccounts.count == viewModel.accounts.count
    }

    private func toggleSelection(for account: BillAccount) {
        if selectedAccounts.contains(account) {
            selectedAccounts.remove(account)
        } else {
            selectedAccounts.insert(account)
        }
    }

    private var totalAmount: String {
        let total = viewModel.accounts.reduce(Decimal.zero) { $0 + $1.amount }
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "CLP"
        formatter.maximumFractionDigits = 0
        return formatter.string(from: total as NSDecimalNumber) ?? "$0"
    }

    private var selectedTotal: Decimal {
        selectedAccounts.reduce(Decimal.zero) { $0 + $1.amount }
    }

    private var selectedTotalFormatted: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "CLP"
        formatter.maximumFractionDigits = 0
        return formatter.string(from: selectedTotal as NSDecimalNumber) ?? "$0"
    }
}
