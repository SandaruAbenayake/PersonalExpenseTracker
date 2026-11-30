//
//  ViewController.swift
//  PersonalExpenseTracker
//
//  Created by Sandaru Abenayake on 2026-12-01.
//


import UIKit

class ViewController: UIViewController {

    // MARK: - UI Elements

    private let titleLabel = UILabel()
    private let balanceLabel = UILabel()
    private let incomeLabel = UILabel()
    private let expenseLabel = UILabel()

    override func viewDidLoad() {
        super.viewDidLoad()

        setupUI()
    }

    // MARK: - Setup UI

    private func setupUI() {

        view.backgroundColor = UIColor.systemGroupedBackground

        // Screen title
        titleLabel.text = "My Expenses"
        titleLabel.font = .systemFont(
            ofSize: 28,
            weight: .bold
        )

        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(titleLabel)

        // Balance card
        let balanceCard = createCard(
            title: "Total Balance",
            value: "LKR 125,000.00",
            color: .systemBlue
        )

        // Income card
        let incomeCard = createCard(
            title: "Total Income",
            value: "LKR 150,000.00",
            color: .systemGreen
        )

        // Expense card
        let expenseCard = createCard(
            title: "Total Expenses",
            value: "LKR 25,000.00",
            color: .systemRed
        )

        let stackView = UIStackView(
            arrangedSubviews: [
                balanceCard,
                incomeCard,
                expenseCard
            ]
        )

        stackView.axis = .vertical
        stackView.spacing = 16
        stackView.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(stackView)

        // Layout constraints
        NSLayoutConstraint.activate([

            titleLabel.topAnchor.constraint(
                equalTo: view.safeAreaLayoutGuide.topAnchor,
                constant: 24
            ),

            titleLabel.leadingAnchor.constraint(
                equalTo: view.leadingAnchor,
                constant: 24
            ),

            stackView.topAnchor.constraint(
                equalTo: titleLabel.bottomAnchor,
                constant: 24
            ),

            stackView.leadingAnchor.constraint(
                equalTo: view.leadingAnchor,
                constant: 24
            ),

            stackView.trailingAnchor.constraint(
                equalTo: view.trailingAnchor,
                constant: -24
            )
        ])
    }

    // MARK: - Create Cards

    private func createCard(
        title: String,
        value: String,
        color: UIColor
    ) -> UIView {

        let card = UIView()

        card.backgroundColor = .secondarySystemGroupedBackground
        card.layer.cornerRadius = 16
        card.translatesAutoresizingMaskIntoConstraints = false

        let titleText = UILabel()
        titleText.text = title
        titleText.font = .systemFont(
            ofSize: 16,
            weight: .medium
        )
        titleText.textColor = .secondaryLabel

        let valueText = UILabel()
        valueText.text = value
        valueText.font = .systemFont(
            ofSize: 24,
            weight: .bold
        )
        valueText.textColor = color

        let stack = UIStackView(
            arrangedSubviews: [
                titleText,
                valueText
            ]
        )

        stack.axis = .vertical
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false

        card.addSubview(stack)

        NSLayoutConstraint.activate([

            stack.topAnchor.constraint(
                equalTo: card.topAnchor,
                constant: 20
            ),

            stack.leadingAnchor.constraint(
                equalTo: card.leadingAnchor,
                constant: 20
            ),

            stack.trailingAnchor.constraint(
                equalTo: card.trailingAnchor,
                constant: -20
            ),

            stack.bottomAnchor.constraint(
                equalTo: card.bottomAnchor,
                constant: -20
            )
        ])

        return card
    }
}

