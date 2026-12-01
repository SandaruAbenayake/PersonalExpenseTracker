//
//  AnalyticsViewModel.swift
//  PersonalExpenseTracker
//

import Foundation

// MARK: - Chart Data Models

struct CategorySummary {
    let category: TransactionCategory
    let total: Double
    let percentage: Double
}

struct TrendPoint: Identifiable {
    let id = UUID()
    let date: Date
    let amount: Double
}

struct MonthlyAmount: Identifiable {
    let id = UUID()
    let month: Date
    let kind: String      // "Income" or "Expenses"
    let amount: Double
}

// MARK: - ViewModel

final class AnalyticsViewModel {

    private let transactionViewModel = TransactionViewModel()

    var selectedType: TransactionType = .expense
    private(set) var selectedMonth: Date = Date().startOfMonth

    // MARK: - Loading

    func loadAnalytics() {
        transactionViewModel.loadTransactions()
    }

    func changeMonth(by value: Int) {
        selectedMonth = Calendar.current.date(
            byAdding: .month,
            value: value,
            to: selectedMonth
        ) ?? selectedMonth
    }

    var monthTitle: String {
        selectedMonth.monthYearDisplay
    }

    private var monthTransactions: [Transaction] {
        transactionViewModel.transactions.filter {
            $0.date.isInSameMonth(as: selectedMonth)
        }
    }

    // MARK: - Totals

    var totalIncome: Double {
        monthTransactions
            .filter { $0.type == .income }
            .reduce(0) { $0 + $1.amount }
    }

    var totalExpenses: Double {
        monthTransactions
            .filter { $0.type == .expense }
            .reduce(0) { $0 + $1.amount }
    }

    var balance: Double {
        totalIncome - totalExpenses
    }

    // MARK: - Category Breakdown (donut chart)

    var categorySummaries: [CategorySummary] {
        summaries(for: selectedType)
    }

    private func summaries(for type: TransactionType) -> [CategorySummary] {

        let filtered = monthTransactions.filter { $0.type == type }
        let grandTotal = filtered.reduce(0) { $0 + $1.amount }

        guard grandTotal > 0 else { return [] }

        let grouped = Dictionary(grouping: filtered, by: { $0.category })

        return grouped
            .map { entry in
                let total = entry.value.reduce(0) { $0 + $1.amount }
                return CategorySummary(
                    category: entry.key,
                    total: total,
                    percentage: total / grandTotal
                )
            }
            .sorted { $0.total > $1.total }
    }

    // MARK: - Running Total (line chart)

    var trendPoints: [TrendPoint] {

        let calendar = Calendar.current

        guard let dayRange = calendar.range(of: .day, in: .month, for: selectedMonth) else {
            return []
        }

        let filtered = monthTransactions.filter { $0.type == selectedType }
        let today = Date()
        let isCurrentMonth = selectedMonth.isInSameMonth(as: today)

        var running = 0.0
        var points: [TrendPoint] = []

        for day in dayRange {

            guard let date = calendar.date(
                byAdding: .day,
                value: day - 1,
                to: selectedMonth
            ) else { continue }

            // Don't draw the future for the current month
            if isCurrentMonth && date > today { break }

            let dayTotal = filtered
                .filter { calendar.isDate($0.date, inSameDayAs: date) }
                .reduce(0) { $0 + $1.amount }

            running += dayTotal
            points.append(TrendPoint(date: date, amount: running))
        }

        return points
    }

    // MARK: - Last 6 Months (bar chart)

    var monthlyComparison: [MonthlyAmount] {

        let calendar = Calendar.current
        var result: [MonthlyAmount] = []

        for offset in stride(from: 5, through: 0, by: -1) {

            guard let month = calendar.date(
                byAdding: .month,
                value: -offset,
                to: selectedMonth
            ) else { continue }

            let items = transactionViewModel.transactions.filter {
                $0.date.isInSameMonth(as: month)
            }

            let income = items
                .filter { $0.type == .income }
                .reduce(0) { $0 + $1.amount }

            let expense = items
                .filter { $0.type == .expense }
                .reduce(0) { $0 + $1.amount }

            result.append(MonthlyAmount(month: month, kind: "Income", amount: income))
            result.append(MonthlyAmount(month: month, kind: "Expenses", amount: expense))
        }

        return result
    }

    // MARK: - Insights

    var topExpenseCategory: CategorySummary? {
        summaries(for: .expense).first
    }

    var averageDailyExpense: Double {

        let calendar = Calendar.current
        let today = Date()

        let days: Int

        if selectedMonth.isInSameMonth(as: today) {
            days = max(calendar.component(.day, from: today), 1)
        } else {
            days = calendar.range(of: .day, in: .month, for: selectedMonth)?.count ?? 30
        }

        return totalExpenses / Double(days)
    }

    var largestExpense: Transaction? {
        monthTransactions
            .filter { $0.type == .expense }
            .max { $0.amount < $1.amount }
    }

    /// Share of income that was not spent. nil when there is no income.
    var savingsRate: Double? {
        guard totalIncome > 0 else { return nil }
        return balance / totalIncome
    }
}
