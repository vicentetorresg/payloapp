import Foundation

@MainActor
final class AppViewModel: ObservableObject {
    @Published var isAuthenticated = false
    @Published var isLoading = false
    @Published var authError: String?
    @Published var selectedAccount: BillAccount?
    @Published var lastReceipt: PaymentReceipt?
    @Published var paymentError: String?

    @Published var accounts: [BillAccount] = AppViewModel.defaultAccounts
    @Published var paymentInstruments: [PaymentInstrument] = AppViewModel.defaultPaymentInstruments
    @Published var rewards = RewardsState()
    @Published var latestRewardEvent: RewardEvent?

    private let authService: AuthServicing
    private let paymentService: PaymentServicing

    init(
        authService: AuthServicing = AuthService(),
        paymentService: PaymentServicing = PaymentService()
    ) {
        self.authService = authService
        self.paymentService = paymentService
    }

    var biometricsAvailable: Bool {
        authService.canUseBiometrics
    }

    var defaultInstrument: PaymentInstrument? {
        paymentInstruments.first(where: { $0.isDefault }) ?? paymentInstruments.first
    }

    func addPaymentInstrument(_ instrument: PaymentInstrument) {
        var item = instrument
        if paymentInstruments.isEmpty {
            item.isDefault = true
        }
        if item.isDefault {
            for index in paymentInstruments.indices {
                paymentInstruments[index].isDefault = false
            }
        }
        paymentInstruments.append(item)
    }

    func setDefaultInstrument(_ instrument: PaymentInstrument) {
        for index in paymentInstruments.indices {
            paymentInstruments[index].isDefault = paymentInstruments[index].id == instrument.id
        }
    }

    func loginWithPassword(_ password: String) {
        authError = nil
        if authService.authenticate(password: password) {
            isAuthenticated = true
        } else {
            authError = "Clave incorrecta. Usa 1234 en este demo."
        }
    }

    func loginWithBiometrics() async {
        isLoading = true
        authError = nil
        defer { isLoading = false }

        do {
            let success = try await authService.authenticateBiometric()
            if success {
                isAuthenticated = true
            } else {
                authError = "No se pudo autenticar con Face ID."
            }
        } catch {
            authError = error.localizedDescription
        }
    }

    func processPayment(
        account: BillAccount,
        amount: Decimal,
        method: PaymentMethod,
        gateway: PaymentGateway
    ) async {
        isLoading = true
        paymentError = nil
        defer { isLoading = false }

        do {
            let receipt = try await paymentService.pay(
                account: account,
                amount: amount,
                method: method,
                gateway: gateway
            )
            selectedAccount = nil
            lastReceipt = receipt
            applyRewards(for: amount)
        } catch {
            paymentError = (error as? LocalizedError)?.errorDescription ?? "Error inesperado"
        }
    }

    func processBulkPayment(
        accounts: [BillAccount],
        method: PaymentMethod,
        gateway: PaymentGateway
    ) async {
        guard !accounts.isEmpty else { return }
        isLoading = true
        paymentError = nil
        defer { isLoading = false }

        let total = accounts.reduce(Decimal.zero) { $0 + $1.amount }
        let synthetic = BillAccount(
            providerName: "Varias cuentas",
            accountNumber: "-",
            dueDate: Date(),
            amount: total,
            category: "Multiples"
        )
        do {
            let receipt = try await paymentService.pay(
                account: synthetic,
                amount: total,
                method: method,
                gateway: gateway
            )
            selectedAccount = nil
            lastReceipt = receipt
            applyRewards(for: total)
        } catch {
            paymentError = (error as? LocalizedError)?.errorDescription ?? "Error inesperado"
        }
    }

    func dismissReceipt() {
        lastReceipt = nil
    }

    func logout() {
        isAuthenticated = false
        authError = nil
    }

    private func applyRewards(for amount: Decimal) {
        let numeric = (amount as NSDecimalNumber).doubleValue
        let earnedTickets = max(1, Int(numeric / 10_000.0))
        rewards.tickets += earnedTickets
        rewards.completedPayments += 1
        rewards.totalPaid += amount
        latestRewardEvent = RewardEvent(ticketsEarned: earnedTickets, amount: amount, paidAt: Date())
    }
}

private extension AppViewModel {
    static var defaultAccounts: [BillAccount] {
        let calendar = Calendar.current
        return [
            BillAccount(providerName: "MetroGAS", accountNumber: "921-45-8877", dueDate: calendar.date(byAdding: .day, value: 4, to: Date()) ?? Date(), amount: 38640, category: "Gas"),
            BillAccount(providerName: "Enel", accountNumber: "88212013", dueDate: calendar.date(byAdding: .day, value: 7, to: Date()) ?? Date(), amount: 52110, category: "Electricidad"),
            BillAccount(providerName: "TAG", accountNumber: "PAT-HJTR22", dueDate: calendar.date(byAdding: .day, value: 2, to: Date()) ?? Date(), amount: 17090, category: "Autopista"),
            BillAccount(providerName: "Entel", accountNumber: "+56 9 6641 2211", dueDate: calendar.date(byAdding: .day, value: 5, to: Date()) ?? Date(), amount: 28990, category: "Telefonia"),
            BillAccount(providerName: "Aguas Andinas", accountNumber: "55447090", dueDate: calendar.date(byAdding: .day, value: 9, to: Date()) ?? Date(), amount: 24950, category: "Agua")
        ]
    }

    static var defaultPaymentInstruments: [PaymentInstrument] {
        [
            PaymentInstrument(alias: "Visa empresa", provider: "Visa", last4: "4821", kind: .credit, isDefault: true),
            PaymentInstrument(alias: "Debito banco", provider: "Mastercard", last4: "1904", kind: .debit)
        ]
    }
}
