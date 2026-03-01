import Foundation

enum PaymentMethod: String, CaseIterable, Identifiable {
    case creditCard = "TC"
    case debitCard = "TD"

    var id: String { rawValue }
    var title: String {
        switch self {
        case .creditCard: return "Tarjeta de Credito"
        case .debitCard: return "Tarjeta de Debito"
        }
    }
}

enum PaymentGateway: String, CaseIterable, Identifiable {
    case fintoc = "Fintoc"
    case demo = "DemoPay"

    var id: String { rawValue }
}

enum PaymentInstrumentKind: String, CaseIterable, Identifiable {
    case credit
    case debit

    var id: String { rawValue }

    var title: String {
        switch self {
        case .credit: return "Credito"
        case .debit: return "Debito"
        }
    }

    var paymentMethod: PaymentMethod {
        switch self {
        case .credit: return .creditCard
        case .debit: return .debitCard
        }
    }
}

struct PaymentInstrument: Identifiable, Hashable {
    let id: UUID
    var alias: String
    var provider: String
    var last4: String
    var kind: PaymentInstrumentKind
    var isDefault: Bool

    init(
        id: UUID = UUID(),
        alias: String,
        provider: String,
        last4: String,
        kind: PaymentInstrumentKind,
        isDefault: Bool = false
    ) {
        self.id = id
        self.alias = alias
        self.provider = provider
        self.last4 = String(last4.suffix(4))
        self.kind = kind
        self.isDefault = isDefault
    }

    var maskedNumber: String {
        "**** \(last4)"
    }
}

struct RewardEvent: Identifiable {
    let id = UUID()
    let ticketsEarned: Int
    let amount: Decimal
    let paidAt: Date

    var message: String {
        "Ganaste \(ticketsEarned) ticket\(ticketsEarned == 1 ? "" : "s") por este pago."
    }
}

struct RewardsState {
    var tickets: Int = 0
    var completedPayments: Int = 0
    var totalPaid: Decimal = 0

    let nextDrawTarget: Int = 50

    var progressToDraw: Double {
        guard nextDrawTarget > 0 else { return 0 }
        return min(Double(tickets) / Double(nextDrawTarget), 1.0)
    }
}

struct PaymentReceipt: Identifiable {
    let id = UUID()
    let providerName: String
    let amount: Decimal
    let paidAt: Date
    let method: PaymentMethod
    let gateway: PaymentGateway
    let receiptCode: String

    var formattedAmount: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "CLP"
        formatter.maximumFractionDigits = 0
        return formatter.string(from: amount as NSDecimalNumber) ?? "$0"
    }

    init(
        providerName: String,
        amount: Decimal,
        paidAt: Date,
        method: PaymentMethod,
        gateway: PaymentGateway
    ) {
        self.providerName = providerName
        self.amount = amount
        self.paidAt = paidAt
        self.method = method
        self.gateway = gateway
        self.receiptCode = "SVP-\(UUID().uuidString.prefix(8).uppercased())"
    }
}
