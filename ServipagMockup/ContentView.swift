import SwiftUI

private enum RootTab: Hashable {
    case home
    case account
}

struct ContentView: View {
    @EnvironmentObject private var viewModel: AppViewModel
    @State private var selectedTab: RootTab = .home

    var body: some View {
        Group {
            if viewModel.isAuthenticated {
                TabView(selection: $selectedTab) {
                    DashboardView()
                        .tabItem {
                            Label("Inicio", systemImage: "house.fill")
                        }
                        .tag(RootTab.home)

                    MyAccountView {
                        selectedTab = .home
                    }
                    .tabItem {
                        Label("Mi cuenta", systemImage: "person.crop.circle.fill")
                    }
                    .tag(RootTab.account)
                }
                .tint(Color(red: 0.00, green: 0.56, blue: 0.67))
            } else {
                LoginView()
            }
        }
        .animation(.easeInOut(duration: 0.28), value: viewModel.isAuthenticated)
        .onChange(of: viewModel.isAuthenticated) { _, isAuthenticated in
            if isAuthenticated {
                selectedTab = .home
            }
        }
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
