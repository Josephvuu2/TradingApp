import SwiftUI

struct TradeHistoryView: View {

    @ObservedObject var store = TradeStore.shared

    var body: some View {

        List {

            if store.trades.isEmpty {

                Text("No trades recorded yet.")
                    .foregroundColor(.secondary)

            } else {

                ForEach(store.trades) { trade in

                    NavigationLink {

                        TradeDetailView(trade: trade)

                    } label: {

                        HStack {

                            VStack(alignment: .leading, spacing: 5) {

                                Text(trade.symbol)
                                    .font(.headline)

                                Text(trade.direction)
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)

                                Text(trade.date, style: .date)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }

                            Spacer()

                            VStack(alignment: .trailing, spacing: 5) {

                                Text(trade.isOpen ? "Open" : "Closed")
                                    .font(.subheadline)
                                    .foregroundColor(
                                        trade.isOpen ? .blue : .gray
                                    )

                                if !trade.isOpen {

                                    Text(String(format: "$%.2f",
                                                trade.profitLoss))
                                        .fontWeight(.semibold)
                                        .foregroundColor(
                                            trade.profitLoss >= 0
                                            ? .green : .red
                                        )
                                }
                            }
                        }
                        .padding(.vertical, 5)
                    }
                }
                .onDelete(perform: deleteTrade)
            }
        }
        .navigationTitle("Trade History")
        .toolbar {
            EditButton()
        }
    }

    private func deleteTrade(at offsets: IndexSet) {

        let tradesToDelete = offsets.map {
            store.trades[$0]
        }

        for trade in tradesToDelete {
            store.deleteTrade(trade)
        }
    }
}

#Preview {
    NavigationStack {
        TradeHistoryView()
    }
}
