//
//  DashboardViewModel.swift
//  PersonalExpenseTracker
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

    var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())

        let base: String
        switch hour {
        case 5..<12: base = "Good Morning"
        case 12..<17: base = "Good Afternoon"
        default: base = "Good Evening"
        }

        let name = PreferencesService.shared.userName
        return name.isEmpty ? "\(base) 👋" : "\(base), \(name) 👋"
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
