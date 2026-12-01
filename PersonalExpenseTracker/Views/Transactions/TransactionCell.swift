//
//  TransactionCell.swift
//  PersonalExpenseTracker
//

import UIKit

final class TransactionCell: UITableViewCell {

    static let reuseIdentifier = "TransactionCell"

    private let rowView = TransactionRowView()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)

        backgroundColor = .clear
        selectionStyle = .none

        rowView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(rowView)

        NSLayoutConstraint.activate([
            rowView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 6),
            rowView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -6),
            rowView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            rowView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16)
        ])
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func configure(with transaction: Transaction) {
        rowView.configure(with: transaction)
    }
}
