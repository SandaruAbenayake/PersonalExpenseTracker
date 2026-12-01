//
//  TransactionViewModel.swift
//  PersonalExpenseTracker
//

import Foundation

enum TransactionFilter: Int, CaseIterable {
    case all
    case income
    case expense

    var title: String {
        switch self {
        case .all: return "All"
        case .income: return "Income"
        case .expense: return "Expenses"
        }
    }
}

final class TransactionViewModel {

    private let service = CoreDataService.shared

    private(set) var transactions: [Transaction] = []

    var onDataUpdated: (() -> Void)?
    var onError: ((String) -> Void)?

    // MARK: - Load Transactions

    func loadTransactions() {

        do {
            transactions = try service.fetchTransactions()
            onDataUpdated?()

        } catch {
            report(error, action: "Fetch")
        }
    }

    // MARK: - Add Transaction

    @discardableResult
    func addTransaction(_ transaction: Transaction) -> Bool {

        do {
            try service.addTransaction(transaction)
            loadTransactions()
            return true

        } catch {
            report(error, action: "Add")
            return false
        }
    }

    // MARK: - Update Transaction

    @discardableResult
    func updateTransaction(_ transaction: Transaction) -> Bool {

        do {
            try service.updateTransaction(transaction)
            loadTransactions()
            return true

        } catch {
            report(error, action: "Update")
            return false
        }
    }

    // MARK: - Delete Transaction

    @discardableResult
    func deleteTransaction(id: UUID) -> Bool {

        do {
            try service.deleteTransaction(id: id)
            loadTransactions()
            return true

        } catch {
            report(error, action: "Delete")
            return false
        }
    }

    // MARK: - Search & Filter

    func filtered(
        by filter: TransactionFilter,
        searchText: String
    ) -> [Transaction] {

        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)

        return transactions.filter { transaction in

            switch filter {
            case .income where transaction.type != .income:
                return false
            case .expense where transaction.type != .expense:
                return false
            default:
                break
            }

            guard !query.isEmpty else { return true }

            return transaction.title.localizedCaseInsensitiveContains(query)
                || transaction.category.rawValue.localizedCaseInsensitiveContains(query)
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

    // MARK: - Errors

    private func report(_ error: Error, action: String) {
        print("\(action) error: \(error.localizedDescription)")
        onError?(error.localizedDescription)
    }
}
