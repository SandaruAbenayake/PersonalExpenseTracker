//
//  CoreDataService.swift
//  PersonalExpenseTracker
//

import Foundation
import CoreData

enum CoreDataError: LocalizedError {
    case notFound

    var errorDescription: String? {
        switch self {
        case .notFound: return "The transaction could not be found."
        }
    }
}

final class CoreDataService {

    static let shared = CoreDataService()

    private let container: NSPersistentContainer

    private var context: NSManagedObjectContext {
        container.viewContext
    }

    private init() {

        container = NSPersistentContainer(
            name: "PersonalExpenseTracker"
        )

        container.loadPersistentStores { _, error in

            if let error = error {
                fatalError(
                    "Core Data error: \(error.localizedDescription)"
                )
            }
        }

        container.viewContext.mergePolicy =
            NSMergeByPropertyObjectTrumpMergePolicy
    }

    // MARK: - Add Transaction

    func addTransaction(_ transaction: Transaction) throws {

        let entity = TransactionEntity(context: context)

        entity.id = transaction.id
        entity.title = transaction.title
        entity.amount = transaction.amount
        entity.category = transaction.category.rawValue
        entity.date = transaction.date
        entity.type = transaction.type.rawValue

        try context.save()
    }

    // MARK: - Fetch Transactions

    func fetchTransactions() throws -> [Transaction] {

        let request = NSFetchRequest<TransactionEntity>(
            entityName: "TransactionEntity"
        )

        request.sortDescriptors = [
            NSSortDescriptor(
                key: "date",
                ascending: false
            )
        ]

        let entities = try context.fetch(request)

        return entities.compactMap { entity in

            guard
                let id = entity.id,
                let title = entity.title,
                let categoryString = entity.category,
                let category = TransactionCategory(
                    rawValue: categoryString
                ),
                let date = entity.date,
                let typeString = entity.type,
                let type = TransactionType(
                    rawValue: typeString
                )
            else {
                return nil
            }

            return Transaction(
                id: id,
                title: title,
                amount: entity.amount,
                category: category,
                date: date,
                type: type
            )
        }
    }

    // MARK: - Update Transaction

    func updateTransaction(_ transaction: Transaction) throws {

        let request = NSFetchRequest<TransactionEntity>(
            entityName: "TransactionEntity"
        )

        request.predicate = NSPredicate(
            format: "id == %@",
            transaction.id as CVarArg
        )

        request.fetchLimit = 1

        guard let entity = try context.fetch(request).first else {
            throw CoreDataError.notFound
        }

        entity.title = transaction.title
        entity.amount = transaction.amount
        entity.category = transaction.category.rawValue
        entity.date = transaction.date
        entity.type = transaction.type.rawValue

        try context.save()
    }

    // MARK: - Delete Transaction

    func deleteTransaction(id: UUID) throws {

        let request = NSFetchRequest<TransactionEntity>(
            entityName: "TransactionEntity"
        )

        request.predicate = NSPredicate(
            format: "id == %@",
            id as CVarArg
        )

        let results = try context.fetch(request)

        guard !results.isEmpty else {
            throw CoreDataError.notFound
        }

        for entity in results {
            context.delete(entity)
        }

        try context.save()
    }

    // MARK: - Delete All

    func deleteAllTransactions() throws {

        let request = NSFetchRequest<TransactionEntity>(
            entityName: "TransactionEntity"
        )

        for entity in try context.fetch(request) {
            context.delete(entity)
        }

        try context.save()
    }
}
