import SwiftUI

struct HomeView: View {

    @ObservedObject var store = TradeStore.shared

    var openTrades: Int {
        store.trades.filter { $0.isOpen }.count
    }

    var closedTrades: Int {
        store.trades.filter { !$0.isOpen }.count
    }

    var totalProfitLoss: Double {
        store.trades.reduce(0) { $0 + $1.profitLoss }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {

                    Text("Trading Journal")
                        .font(.largeTitle)
                        .fontWeight(.bold)

                    Text("Trading Dashboard")
                        .font(.headline)
                        .foregroundColor(.secondary)

                    VStack(spacing: 15) {

                        HStack {
                            Text("Total Trades")
                            Spacer()
                            Text("\(store.trades.count)")
                        }

                        Divider()

                        HStack {
                            Text("Open Trades")
                            Spacer()
                            Text("\(openTrades)")
                        }

                        Divider()

                        HStack {
                            Text("Closed Trades")
                            Spacer()
                            Text("\(closedTrades)")
                        }

                        Divider()

                        HStack {
                            Text("Total Profit/Loss")
                            Spacer()

                            Text(String(format: "$%.2f",
                                        totalProfitLoss))
                                .foregroundColor(
                                    totalProfitLoss >= 0
                                    ? .green : .red
                                )
                        }
                    }
                    .padding()
                    .background(Color.gray.opacity(0.12))
                    .cornerRadius(12)

                    NavigationLink {
                        AddTradeView()
                    } label: {
                        Label("Add Trade", systemImage: "plus.circle")
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(12)
                    }

                    NavigationLink {
                        TradeHistoryView()
                    } label: {
                        Label("Trade History", systemImage: "clock")
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(12)
                    }
                }
                .padding()
            }
            .navigationTitle("Home")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

#Preview {
    HomeView()
}
