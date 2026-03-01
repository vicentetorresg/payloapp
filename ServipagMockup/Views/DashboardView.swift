import SwiftUI

struct DashboardView: View {
    @EnvironmentObject private var viewModel: AppViewModel
    @State private var selectedAccounts: Set<BillAccount> = []
    @State private var showAddAccount = false

    var body: some View {
        NavigationStack {
            ZStack {
                Color(red: 0.95, green: 0.99, blue: 0.98).ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 16) {
                        header

                        rewardStrip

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
                    }
                    .padding(.top, 8)
                    .padding(.bottom, 96)
                }
            }
            .navigationTitle("Paylo")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        showAddAccount = true
                    } label: {
                        Label("Agregar", systemImage: "plus.circle.fill")
                    }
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
                BrandLogoView(size: 46, cornerRadius: 12)

                VStack(alignment: .leading, spacing: 4) {
                    Text("Paylo")
                        .font(.title2.bold())
                        .foregroundStyle(.white)
                    Text("Tu centro de pagos y recaudacion")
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
                colors: [Color(red: 0.01, green: 0.23, blue: 0.45), Color(red: 0.00, green: 0.49, blue: 0.66), Color(red: 0.00, green: 0.69, blue: 0.58)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .shadow(color: .black.opacity(0.20), radius: 22, x: 0, y: 12)
        .padding(.horizontal, 20)
    }

    private var rewardStrip: some View {
        HStack(spacing: 10) {
            Image(systemName: "gift.fill")
                .foregroundStyle(Color(red: 0.00, green: 0.45, blue: 0.69))
            Text("Llevas \(viewModel.rewards.tickets) tickets para sorteos de viajes y autos")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(Color(red: 0.00, green: 0.35, blue: 0.48))
            Spacer()
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(Color(red: 0.86, green: 0.98, blue: 0.95))
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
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
                let method = viewModel.defaultInstrument?.kind.paymentMethod ?? .creditCard
                Task {
                    await viewModel.processBulkPayment(
                        accounts: Array(selectedAccounts),
                        method: method,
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
            .tint(Color(red: 0.00, green: 0.54, blue: 0.61))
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
