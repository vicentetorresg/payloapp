import Foundation

struct BillAccount: Identifiable, Hashable {
    let id = UUID()
    let providerName: String
    let accountNumber: String
    let dueDate: Date
    let amount: Decimal
    let category: String

    var formattedAmount: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "CLP"
        formatter.maximumFractionDigits = 0
        return formatter.string(from: amount as NSDecimalNumber) ?? "$0"
    }

    var dueDateText: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "es_CL")
        formatter.dateStyle = .medium
        return formatter.string(from: dueDate)
    }
}
