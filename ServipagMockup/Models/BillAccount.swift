import Foundation

func formatCLP(_ amount: Decimal) -> String {
    let formatter = NumberFormatter()
    formatter.numberStyle = .currency
    formatter.currencyCode = "CLP"
    formatter.locale = Locale(identifier: "es_CL")
    formatter.maximumFractionDigits = 0

    let raw = formatter.string(from: amount as NSDecimalNumber) ?? "$0"
    return raw
        .replacingOccurrences(of: "\u{00A0}", with: "")
        .replacingOccurrences(of: " ", with: "")
}

struct BillAccount: Identifiable, Hashable {
    let id = UUID()
    let providerName: String
    let accountNumber: String
    let dueDate: Date
    let amount: Decimal
    let category: String

    var formattedAmount: String {
        formatCLP(amount)
    }

    var dueDateText: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "es_CL")
        formatter.dateStyle = .medium
        return formatter.string(from: dueDate)
    }
}
