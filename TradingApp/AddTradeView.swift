import SwiftUI

struct AddTradeView: View {

    @ObservedObject var store = TradeStore.shared
    @Environment(\.dismiss) var dismiss

    @State private var symbol = ""
    @State private var direction = "Long"
    @State private var entryPrice = ""
    @State private var quantity = ""
    @State private var showError = false

    var body: some View {
        Form {

            Section("Trade Information") {

                TextField("Symbol (AAPL, TSLA, etc.)",
                          text: $symbol)
                    .textInputAutocapitalization(.characters)
                    .autocorrectionDisabled()

                Picker("Direction", selection: $direction) {
                    Text("Long").tag("Long")
                    Text("Short").tag("Short")
                }
                .pickerStyle(.segmented)
            }

            Section("Trade Details") {

                TextField("Entry Price", text: $entryPrice)
                    .keyboardType(.decimalPad)

                TextField("Quantity", text: $quantity)
                    .keyboardType(.decimalPad)
            }

            Section {
                Button {
                    saveTrade()
                } label: {
                    Text("Save Trade")
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity)
                }
            }
        }
        .navigationTitle("Add Trade")
        .alert("Invalid Information",
               isPresented: $showError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Please enter a valid symbol, entry price, and quantity.")
        }
    }

    private func saveTrade() {

        let cleanSymbol = symbol
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .uppercased()

        guard !cleanSymbol.isEmpty,
              let entry = Double(entryPrice),
              let qty = Double(quantity),
              entry.isFinite,
              qty.isFinite,
              entry > 0,
              qty > 0 else {

            showError = true
            return
        }

        let trade = Trade(
            symbol: cleanSymbol,
            direction: direction,
            entryPrice: entry,
            exitPrice: nil,
            quantity: qty
        )

        store.addTrade(trade)
        dismiss()
    }
}

#Preview {
    NavigationStack {
        AddTradeView()
    }
}
