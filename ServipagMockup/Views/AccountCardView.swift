import SwiftUI

struct AccountCardView: View {
    let account: BillAccount
    let isSelected: Bool
    let onToggleSelect: () -> Void
    let onPay: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top, spacing: 10) {
                Button(action: onToggleSelect) {
                    Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundStyle(isSelected ? Color(red: 0.00, green: 0.74, blue: 0.64) : .secondary)
                }
                .buttonStyle(.plain)

                VStack(alignment: .leading, spacing: 4) {
                    Text(account.providerName)
                        .font(.headline)
                    Text(account.category)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Color(red: 0.00, green: 0.46, blue: 0.76))
                }

                Spacer()

                Text(account.formattedAmount)
                    .font(.title3.weight(.bold))
                    .foregroundStyle(Color(red: 0.00, green: 0.38, blue: 0.67))
            }

            VStack(alignment: .leading, spacing: 6) {
                Text("Cuenta: \(account.accountNumber)")
                    .font(.subheadline)
                Text("Vence: \(account.dueDateText)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Button(action: onPay) {
                Label("Pagar ahora", systemImage: "creditcard.fill")
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 11)
            }
            .buttonStyle(.borderedProminent)
            .tint(Color(red: 0.00, green: 0.49, blue: 0.83))
        }
        .padding(16)
        .background(
            LinearGradient(
                colors: [Color.white, Color(red: 0.97, green: 0.99, blue: 1.0)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(isSelected ? Color(red: 0.00, green: 0.68, blue: 0.74) : Color.black.opacity(0.06), lineWidth: isSelected ? 2 : 1)
        )
        .shadow(color: .black.opacity(0.08), radius: 18, x: 0, y: 10)
        .contentShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .onTapGesture {
            onToggleSelect()
        }
    }
}
