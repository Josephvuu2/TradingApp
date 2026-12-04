//
//  Trade.swift
//  TradingApp
//
//  Created by Joseph Vu on 11/22/26.
//

import Foundation

struct Trade: Codable, Identifiable {

    var id = UUID()
    var symbol: String
    var direction: String
    var entryPrice: Double
    var exitPrice: Double?
    var quantity: Double
    var date = Date()
    var closedDate: Date? = nil

    var isOpen: Bool {
        return exitPrice == nil
    }

    var profitLoss: Double {

        guard let exitPrice = exitPrice else {
            return 0
        }

        if direction == "Long" {
            return (exitPrice - entryPrice) * quantity
        } else {
            return (entryPrice - exitPrice) * quantity
        }
    }
}

