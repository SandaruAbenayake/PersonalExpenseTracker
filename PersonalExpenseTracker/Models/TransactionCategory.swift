//
//  TransactionCategory.swift
//  PersonalExpenseTracker
//
//  Created by Sandaru Abenayake on 2026-12-01.
//


import Foundation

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
}
