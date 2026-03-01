import Foundation
import LocalAuthentication

protocol AuthServicing {
    func authenticateBiometric() async throws -> Bool
    func authenticate(password: String) -> Bool
    var canUseBiometrics: Bool { get }
}

final class AuthService: AuthServicing {
    var canUseBiometrics: Bool {
        let context = LAContext()
        var error: NSError?
        return context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error)
    }

    func authenticateBiometric() async throws -> Bool {
        let context = LAContext()
        context.localizedCancelTitle = "Usar clave"

        return try await withCheckedThrowingContinuation { continuation in
            var error: NSError?
            guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) else {
                continuation.resume(returning: false)
                return
            }

            context.evaluatePolicy(
                .deviceOwnerAuthenticationWithBiometrics,
                localizedReason: "Ingresa de forma segura a Servipag"
            ) { success, evaluationError in
                if let evaluationError {
                    continuation.resume(throwing: evaluationError)
                    return
                }
                continuation.resume(returning: success)
            }
        }
    }

    func authenticate(password: String) -> Bool {
        // Demo: en produccion debe validarse contra backend seguro.
        password == "1234"
    }
}
