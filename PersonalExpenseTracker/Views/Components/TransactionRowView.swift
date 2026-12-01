//
//  TransactionRowView.swift
//  PersonalExpenseTracker
//

import UIKit

/// Reusable card-style row used on the Dashboard and in the Transactions list.
final class TransactionRowView: UIView {

    private let iconView = UIImageView()
    private let titleLabel = UILabel()
    private let subtitleLabel = UILabel()
    private let amountLabel = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setup() {

        backgroundColor = .secondarySystemGroupedBackground
        layer.cornerRadius = 14

        iconView.contentMode = .center
        iconView.layer.cornerRadius = 20
        iconView.clipsToBounds = true
        iconView.translatesAutoresizingMaskIntoConstraints = false

        titleLabel.font = .systemFont(ofSize: 15, weight: .semibold)
        titleLabel.textColor = .label
        titleLabel.numberOfLines = 1

        subtitleLabel.font = .systemFont(ofSize: 12)
        subtitleLabel.textColor = .secondaryLabel
        subtitleLabel.numberOfLines = 1

        amountLabel.font = .systemFont(ofSize: 14, weight: .bold)
        amountLabel.textAlignment = .right
        amountLabel.setContentHuggingPriority(.required, for: .horizontal)
        amountLabel.setContentCompressionResistancePriority(.required, for: .horizontal)

        let textStack = UIStackView(arrangedSubviews: [titleLabel, subtitleLabel])
        textStack.axis = .vertical
        textStack.spacing = 4

        let mainStack = UIStackView(arrangedSubviews: [iconView, textStack, amountLabel])
        mainStack.axis = .horizontal
        mainStack.alignment = .center
        mainStack.spacing = 12
        mainStack.translatesAutoresizingMaskIntoConstraints = false

        addSubview(mainStack)

        NSLayoutConstraint.activate([
            iconView.widthAnchor.constraint(equalToConstant: 40),
            iconView.heightAnchor.constraint(equalToConstant: 40),

            mainStack.topAnchor.constraint(equalTo: topAnchor, constant: 14),
            mainStack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 14),
            mainStack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -14),
            mainStack.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -14)
        ])
    }

    func configure(with transaction: Transaction) {

        let color = transaction.category.color
        let isIncome = transaction.type == .income
        let sign = isIncome ? "+" : "-"

        iconView.image = UIImage(systemName: transaction.category.icon)
        iconView.tintColor = color
        iconView.backgroundColor = color.withAlphaComponent(0.15)

        titleLabel.text = transaction.title
        subtitleLabel.text = "\(transaction.category.rawValue) • \(transaction.date.shortDisplay)"

        amountLabel.text = "\(sign)\(transaction.amount.asMoney)"
        amountLabel.textColor = isIncome ? .systemGreen : .systemRed
    }
}
