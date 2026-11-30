//
//  Transaction.swift
//  PersonalExpenseTracker
//
//  Created by Sandaru Abenayake on 2026-12-01.
//


import Foundation

enum TransactionType: String {
    case income
    case expense
}

struct Transaction {

    let id: UUID
    var title: String
    var amount: Double
    var category: TransactionCategory
    var date: Date
    var type: TransactionType

    init(
        id: UUID = UUID(),
        title: String,
        amount: Double,
        category: TransactionCategory,
        date: Date = Date(),
        type: TransactionType
    ) {
        self.id = id
        self.title = title
        self.amount = amount
        self.category = category
        self.date = date
        self.type = type
    }
}


