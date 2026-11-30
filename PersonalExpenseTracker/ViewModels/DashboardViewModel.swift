//
//  DashboardViewModel.swift
//  PersonalExpenseTracker
//
//  Created by Sandaru Abenayake on 2026-12-01.
//

import Foundation

final class DashboardViewModel {

    private let transactionViewModel = TransactionViewModel()

    var totalIncome: Double {
        transactionViewModel.totalIncome
    }

    var totalExpenses: Double {
        transactionViewModel.totalExpenses
    }

    var totalBalance: Double {
        transactionViewModel.totalBalance
    }

    var recentTransactions: [Transaction] {
        Array(transactionViewModel.transactions.prefix(5))
    }

    var onDataUpdated: (() -> Void)? {
        didSet {
            transactionViewModel.onDataUpdated = { [weak self] in
                self?.onDataUpdated?()
            }
        }
    }

    func loadDashboard() {
        transactionViewModel.loadTransactions()
    }
}

