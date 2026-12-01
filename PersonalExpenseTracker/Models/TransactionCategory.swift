//
//  TransactionCategory.swift
//  PersonalExpenseTracker
//

import UIKit

enum TransactionCategory: String, CaseIterable {

    // Income categories
    case salary = "Salary"
    case business = "Business"
    case investment = "Investment"
    case freelance = "Freelance"
    case otherIncome = "Other Income"

    // Expense categories
    case food = "Food"
    case transport = "Transport"
    case shopping = "Shopping"
    case bills = "Bills"
    case health = "Health"
    case entertainment = "Entertainment"
    case education = "Education"
    case otherExpense = "Other Expense"

    var type: TransactionType {
        switch self {
        case .salary, .business, .investment, .freelance, .otherIncome:
            return .income
        default:
            return .expense
        }
    }

    var icon: String {
        switch self {
        case .salary: return "banknote"
        case .business: return "building.2"
        case .investment: return "chart.line.uptrend.xyaxis"
        case .freelance: return "laptopcomputer"
        case .otherIncome: return "plus.circle"

        case .food: return "fork.knife"
        case .transport: return "car"
        case .shopping: return "bag"
        case .bills: return "doc.text"
        case .health: return "heart"
        case .entertainment: return "gamecontroller"
        case .education: return "book"
        case .otherExpense: return "ellipsis.circle"
        }
    }

    var color: UIColor {
        switch self {
        case .salary: return .systemGreen
        case .business: return .systemBrown
        case .investment: return .systemMint
        case .freelance: return .systemTeal
        case .otherIncome: return .systemIndigo

        case .food: return .systemOrange
        case .transport: return .systemBlue
        case .shopping: return .systemPurple
        case .bills: return .systemRed
        case .health: return .systemPink
        case .entertainment: return .systemYellow
        case .education: return .systemCyan
        case .otherExpense: return .systemGray
        }
    }

    static func categories(for type: TransactionType) -> [TransactionCategory] {
        allCases.filter { $0.type == type }
    }

    static func defaultCategory(for type: TransactionType) -> TransactionCategory {
        type == .income ? .salary : .food
    }
}
