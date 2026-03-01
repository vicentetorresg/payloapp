import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var viewModel: AppViewModel

    var body: some View {
        Group {
            if viewModel.isAuthenticated {
                TabView {
                    DashboardView()
                        .tabItem {
                            Label("Inicio", systemImage: "house.fill")
                        }

                    MyAccountView()
                        .tabItem {
                            Label("Mi cuenta", systemImage: "person.crop.circle.fill")
                        }
                }
                .tint(Color(red: 0.00, green: 0.56, blue: 0.67))
            } else {
                LoginView()
            }
        }
        .animation(.easeInOut(duration: 0.28), value: viewModel.isAuthenticated)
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
