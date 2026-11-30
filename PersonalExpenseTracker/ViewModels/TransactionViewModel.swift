//
//  TransactionViewModel.swift
//  PersonalExpenseTracker
//
//  Created by Sandaru Abenayake on 2026-12-01.
//

import Foundation

final class TransactionViewModel {

    private let service = CoreDataService.shared

    private(set) var transactions: [Transaction] = []

    var onDataUpdated: (() -> Void)?

    // MARK: - Load Transactions

    func loadTransactions() {

        do {
            transactions = try service.fetchTransactions()
            onDataUpdated?()

        } catch {
            print("Fetch error: \(error.localizedDescription)")
        }
    }

    // MARK: - Add Transaction

    func addTransaction(_ transaction: Transaction) {

        do {
            try service.addTransaction(transaction)
            loadTransactions()

        } catch {
            print("Add error: \(error.localizedDescription)")
        }
    }

    // MARK: - Update Transaction

    func updateTransaction(_ transaction: Transaction) {

        do {
            try service.updateTransaction(transaction)
            loadTransactions()

        } catch {
            print("Update error: \(error.localizedDescription)")
        }
    }

    // MARK: - Delete Transaction

    func deleteTransaction(id: UUID) {

        do {
            try service.deleteTransaction(id: id)
            loadTransactions()

        } catch {
            print("Delete error: \(error.localizedDescription)")
        }
    }

    // MARK: - Calculations

    var totalIncome: Double {
        transactions
            .filter { $0.type == .income }
            .reduce(0) { $0 + $1.amount }
    }

    var totalExpenses: Double {
        transactions
            .filter { $0.type == .expense }
            .reduce(0) { $0 + $1.amount }
    }

    var totalBalance: Double {
        totalIncome - totalExpenses
    }
}

