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
