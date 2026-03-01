import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var viewModel: AppViewModel

    var body: some View {
        Group {
            if viewModel.isAuthenticated {
                DashboardView()
            } else {
                LoginView()
            }
        }
        .animation(.easeInOut(duration: 0.3), value: viewModel.isAuthenticated)
        .sheet(item: $viewModel.selectedAccount) { account in
            PaymentView(account: account)
                .environmentObject(viewModel)
        }
        .fullScreenCover(item: $viewModel.lastReceipt) { receipt in
            SuccessView(receipt: receipt)
                .environmentObject(viewModel)
        }
    }
}
