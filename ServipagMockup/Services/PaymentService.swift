import Foundation

protocol PaymentServicing {
    func pay(
        account: BillAccount,
        amount: Decimal,
        method: PaymentMethod,
        gateway: PaymentGateway
    ) async throws -> PaymentReceipt
}

enum PaymentError: LocalizedError {
    case invalidAmount
    case network

    var errorDescription: String? {
        switch self {
        case .invalidAmount:
            return "Monto invalido"
        case .network:
            return "No se pudo procesar el pago. Intenta nuevamente."
        }
    }
}

final class PaymentService: PaymentServicing {
    func pay(
        account: BillAccount,
        amount: Decimal,
        method: PaymentMethod,
        gateway: PaymentGateway
    ) async throws -> PaymentReceipt {
        guard amount > 0 else { throw PaymentError.invalidAmount }

        // Simulacion de latencia de pasarela (Fintoc o proveedor similar).
        try await Task.sleep(nanoseconds: 1_300_000_000)

        // Demo: respuesta exitosa deterministica. Reemplaza por integracion real.
        return PaymentReceipt(
            providerName: account.providerName,
            amount: amount,
            paidAt: Date(),
            method: method,
            gateway: gateway
        )
    }
}
