//
//  AnalyticsViewModel.swift
//  PersonalExpenseTracker
//
//  Created by Sandaru Abenayake on 2026-12-01.
//

import Foundation

final class AnalyticsViewModel {

    private let transactionViewModel = TransactionViewModel()

    var totalIncome: Double {
        transactionViewModel.totalIncome
    }

    var totalExpenses: Double {
        transactionViewModel.totalExpenses
    }

    var transactions: [Transaction] {
        transactionViewModel.transactions
    }

    func loadAnalytics() {
        transactionViewModel.loadTransactions()
    }

    func expensesByCategory() -> [(category: String, amount: Double)] {

        let expenses = transactions.filter {
            $0.type == .expense
        }

        let grouped = Dictionary(grouping: expenses) {
            $0.category.rawValue
        }

        return grouped.map { category, items in
            (
                category: category,
                amount: items.reduce(0) {
                    $0 + $1.amount
                }
            )
        }
        .sorted { $0.amount > $1.amount }
    }
}

