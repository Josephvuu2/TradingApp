import SwiftUI

struct TradeDetailView: View {

    @ObservedObject var store = TradeStore.shared
    @Environment(\.dismiss) var dismiss

    let trade: Trade

    @State private var exitPrice = ""
    @State private var showError = false
    @State private var showDelete = false

    var currentTrade: Trade {
        store.trades.first {
            $0.id == trade.id
        } ?? trade
    }

    var body: some View {

        Form {

            Section("Trade Information") {

                LabeledContent("Symbol", value: currentTrade.symbol)

                LabeledContent("Direction", value: currentTrade.direction)

                LabeledContent(
                    "Status",
                    value: currentTrade.isOpen ? "Open" : "Closed"
                )
            }

            Section("Trade Details") {

                LabeledContent(
                    "Entry Price",
                    value: String(format: "$%.2f",
                                  currentTrade.entryPrice)
                )

                LabeledContent(
                    "Quantity",
                    value: String(format: "%.2f",
                                  currentTrade.quantity)
                )

                LabeledContent("Date Opened") {
                    Text(currentTrade.date, style: .date)
                }

                if let exit = currentTrade.exitPrice {

                    LabeledContent(
                        "Exit Price",
                        value: String(format: "$%.2f", exit)
                    )
                }

                if let closedDate = currentTrade.closedDate {

                    LabeledContent("Date Closed") {
                        Text(closedDate, style: .date)
                    }
                }
            }

            if currentTrade.isOpen {

                Section("Close Trade") {

                    TextField("Exit Price", text: $exitPrice)
                        .keyboardType(.decimalPad)

                    Button("Close Trade") {
                        closeTrade()
                    }
                    .frame(maxWidth: .infinity)
                }

            } else {

                Section("Trade Result") {

                    HStack {

                        Text("Profit/Loss")

                        Spacer()

                        Text(String(format: "$%.2f",
                                    currentTrade.profitLoss))
                            .fontWeight(.bold)
                            .foregroundColor(
                                currentTrade.profitLoss >= 0
                                ? .green : .red
                            )
                    }
                }
            }

            Section {

                Button("Delete Trade", role: .destructive) {
                    showDelete = true
                }
                .frame(maxWidth: .infinity)
            }
        }
        .navigationTitle("Trade Details")
        .alert("Invalid Exit Price", isPresented: $showError) {

            Button("OK", role: .cancel) {}

        } message: {

            Text("Please enter a valid exit price.")
        }
        .confirmationDialog(
            "Delete this trade?",
            isPresented: $showDelete,
            titleVisibility: .visible
        ) {

            Button("Delete Trade", role: .destructive) {

                store.deleteTrade(currentTrade)
                dismiss()
            }

            Button("Cancel", role: .cancel) {}
        }
    }

    private func closeTrade() {

        guard let price = Double(exitPrice),
              price.isFinite,
              price > 0 else {

            showError = true
            return
        }

        var updatedTrade = currentTrade

        updatedTrade.exitPrice = price
        updatedTrade.closedDate = Date()

        store.updateTrade(updatedTrade)

        exitPrice = ""
    }
}

#Preview {
    NavigationStack {
        TradeDetailView(
            trade: Trade(
                symbol: "AAPL",
                direction: "Long",
                entryPrice: 150,
                exitPrice: nil,
                quantity: 10
            )
        )
    }
}
