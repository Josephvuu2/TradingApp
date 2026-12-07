//
//  TradeStore.swift
//  TradingApp
//
//  Created by Joseph Vu on 11/22/26.
//

import Foundation
import Combine

class TradeStore: ObservableObject {

    static let shared = TradeStore()

    private let storageKey = "SavedTrades"

    @Published private(set) var trades: [Trade] = []
    
    private init() {
        loadTrades()
    }

    // Add a new trade
    func addTrade(_ trade: Trade) {
        trades.insert(trade, at: 0)
        saveTrades()
    }

    // Update an existing trade
    func updateTrade(_ trade: Trade) {
        if let index = trades.firstIndex(
            where: { $0.id == trade.id }
        ) {
            trades[index] = trade
            saveTrades()
        }
    }

    // Delete a trade
    func deleteTrade(_ trade: Trade) {
        trades.removeAll { $0.id == trade.id }
        saveTrades()
    }

    // Save trades to local storage
    private func saveTrades() {
        if let data = try? JSONEncoder().encode(trades) {
            UserDefaults.standard.set(
                data, forKey: storageKey
            )
        }
    }

    // Load previously saved trades
    private func loadTrades() {
        if let data = UserDefaults.standard.data(
            forKey: storageKey
        ) {
            if let savedTrades = try? JSONDecoder()
                .decode([Trade].self, from: data) {
                trades = savedTrades
            }
        }
    }

    // Calculate total profit and loss
    var totalProfitLoss: Double {
        trades.reduce(0) { $0 + $1.profitLoss }
    }

    // Calculate today's realized profit and loss
    var todaysProfitLoss: Double {
        trades.filter {
            guard let date = $0.closedDate else {
                return false
            }
            return !$0.isOpen &&
                Calendar.current.isDateInToday(date)
        }.reduce(0) { $0 + $1.profitLoss }
    }

    // Calculate account balance
    var accountBalance: Double {
        10000 + totalProfitLoss
    }

    // Count open trades
    var openTrades: Int {
        trades.filter { $0.isOpen }.count
    }

    // Count all trades
    var totalTrades: Int {
        trades.count
    }

    // Calculate win rate
    var winRate: Double {
        let closedTrades = trades.filter { !$0.isOpen }

        guard !closedTrades.isEmpty else {
            return 0
        }

        let winningTrades = closedTrades.filter {
            $0.profitLoss > 0
        }.count

        return Double(winningTrades) /
            Double(closedTrades.count) * 100
    }
}

