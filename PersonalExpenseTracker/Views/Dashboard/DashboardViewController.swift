//
//  DashboardViewController.swift
//  PersonalExpenseTracker
//

import UIKit

class DashboardViewController: UIViewController {

    // MARK: - Properties

    private let viewModel = DashboardViewModel()

    /// Set from MainTabBarController
    var onSeeAllTapped: (() -> Void)?

    private let scrollView = UIScrollView()
    private let contentStack = UIStackView()

    private let greetingLabel = UILabel()
    private let balanceAmountLabel = UILabel()
    private let incomeAmountLabel = UILabel()
    private let expenseAmountLabel = UILabel()

    private let transactionsStack = UIStackView()
    private let emptyLabel = UILabel()

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = .systemGroupedBackground
        title = "Dashboard"
        navigationItem.largeTitleDisplayMode = .never
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .add,
            target: self,
            action: #selector(addTapped)
        )

        setupScrollView()
        setupHeader()
        setupBalanceCard()
        setupSummaryCards()
        setupRecentTransactions()

        viewModel.onDataUpdated = { [weak self] in
            self?.render()
        }
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        viewModel.loadDashboard()
    }

    // MARK: - Layout

    private func setupScrollView() {

        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.showsVerticalScrollIndicator = false
        view.addSubview(scrollView)

        contentStack.axis = .vertical
        contentStack.spacing = 24
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(contentStack)

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            contentStack.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor, constant: 24),
            contentStack.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor, constant: AppConstants.screenPadding),
            contentStack.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor, constant: -AppConstants.screenPadding),
            contentStack.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor, constant: -24),
            contentStack.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor, constant: -AppConstants.screenPadding * 2)
        ])
    }

    private func setupHeader() {

        greetingLabel.text = "Hello!"
        greetingLabel.font = .systemFont(ofSize: 26, weight: .bold)
        greetingLabel.textColor = .label
        greetingLabel.numberOfLines = 0

        let subtitleLabel = UILabel()
        subtitleLabel.text = "Welcome to your personal finance tracker"
        subtitleLabel.font = .systemFont(ofSize: 14)
        subtitleLabel.textColor = .secondaryLabel
        subtitleLabel.numberOfLines = 0

        let headerStack = UIStackView(arrangedSubviews: [greetingLabel, subtitleLabel])
        headerStack.axis = .vertical
        headerStack.spacing = 6

        contentStack.addArrangedSubview(headerStack)
    }

    private func setupBalanceCard() {

        let card = UIView()
        card.backgroundColor = AppConstants.primaryColor
        card.layer.cornerRadius = 22

        let titleLabel = UILabel()
        titleLabel.text = "Total Balance"
        titleLabel.font = .systemFont(ofSize: 15, weight: .medium)
        titleLabel.textColor = UIColor.white.withAlphaComponent(0.85)

        balanceAmountLabel.text = 0.0.asMoney
        balanceAmountLabel.font = .systemFont(ofSize: 32, weight: .bold)
        balanceAmountLabel.textColor = .white
        balanceAmountLabel.adjustsFontSizeToFitWidth = true
        balanceAmountLabel.minimumScaleFactor = 0.7

        let stack = UIStackView(arrangedSubviews: [titleLabel, balanceAmountLabel])
        stack.axis = .vertical
        stack.spacing = 14
        stack.translatesAutoresizingMaskIntoConstraints = false

        card.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: card.topAnchor, constant: 26),
            stack.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 24),
            stack.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -24),
            stack.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -26)
        ])

        contentStack.addArrangedSubview(card)
    }

    private func setupSummaryCards() {

        let incomeCard = createSummaryCard(
            title: "Total Income",
            symbol: "arrow.down.left",
            amountLabel: incomeAmountLabel,
            tintColor: .systemGreen
        )

        let expenseCard = createSummaryCard(
            title: "Total Expenses",
            symbol: "arrow.up.right",
            amountLabel: expenseAmountLabel,
            tintColor: .systemRed
        )

        let cardsStack = UIStackView(arrangedSubviews: [incomeCard, expenseCard])
        cardsStack.axis = .horizontal
        cardsStack.spacing = 12
        cardsStack.distribution = .fillEqually

        contentStack.addArrangedSubview(cardsStack)
    }

    private func createSummaryCard(
        title: String,
        symbol: String,
        amountLabel: UILabel,
        tintColor: UIColor
    ) -> UIView {

        let card = UIView()
        card.backgroundColor = .secondarySystemGroupedBackground
        card.layer.cornerRadius = 18

        let icon = UIImageView(image: UIImage(systemName: symbol))
        icon.tintColor = tintColor
        icon.backgroundColor = tintColor.withAlphaComponent(0.12)
        icon.contentMode = .center
        icon.layer.cornerRadius = 18
        icon.clipsToBounds = true
        icon.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            icon.widthAnchor.constraint(equalToConstant: 36),
            icon.heightAnchor.constraint(equalToConstant: 36)
        ])

        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = .systemFont(ofSize: 13, weight: .medium)
        titleLabel.textColor = .secondaryLabel

        amountLabel.text = 0.0.asMoney
        amountLabel.font = .systemFont(ofSize: 17, weight: .bold)
        amountLabel.textColor = .label
        amountLabel.adjustsFontSizeToFitWidth = true
        amountLabel.minimumScaleFactor = 0.65
        amountLabel.numberOfLines = 1

        let stack = UIStackView(arrangedSubviews: [icon, titleLabel, amountLabel])
        stack.axis = .vertical
        stack.alignment = .leading
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false

        card.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: card.topAnchor, constant: 18),
            stack.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 14),
            stack.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -14),
            stack.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -18)
        ])

        return card
    }

    private func setupRecentTransactions() {

        let titleLabel = UILabel()
        titleLabel.text = "Recent Transactions"
        titleLabel.font = .systemFont(ofSize: 19, weight: .bold)
        titleLabel.textColor = .label

        let seeAllButton = UIButton(type: .system)
        seeAllButton.setTitle("See All", for: .normal)
        seeAllButton.setTitleColor(.systemGreen, for: .normal)
        seeAllButton.titleLabel?.font = .systemFont(ofSize: 14, weight: .semibold)
        seeAllButton.addTarget(self, action: #selector(seeAllTapped), for: .touchUpInside)

        let sectionHeader = UIStackView(arrangedSubviews: [titleLabel, seeAllButton])
        sectionHeader.axis = .horizontal
        sectionHeader.alignment = .center
        sectionHeader.distribution = .equalSpacing

        contentStack.addArrangedSubview(sectionHeader)

        transactionsStack.axis = .vertical
        transactionsStack.spacing = 12

        emptyLabel.text = "No transactions yet.\nTap + to add your first transaction."
        emptyLabel.font = .systemFont(ofSize: 14)
        emptyLabel.textColor = .secondaryLabel
        emptyLabel.textAlignment = .center
        emptyLabel.numberOfLines = 0
        emptyLabel.isHidden = true

        contentStack.addArrangedSubview(transactionsStack)
        contentStack.addArrangedSubview(emptyLabel)
    }

    // MARK: - Render

    private func render() {

        greetingLabel.text = viewModel.greeting

        balanceAmountLabel.text = viewModel.totalBalance.asMoney
        incomeAmountLabel.text = viewModel.totalIncome.asMoney
        expenseAmountLabel.text = viewModel.totalExpenses.asMoney

        transactionsStack.arrangedSubviews.forEach { $0.removeFromSuperview() }

        let recent = viewModel.recentTransactions

        emptyLabel.isHidden = !recent.isEmpty
        transactionsStack.isHidden = recent.isEmpty

        for transaction in recent {
            let row = TransactionRowView()
            row.configure(with: transaction)
            transactionsStack.addArrangedSubview(row)
        }
    }

    // MARK: - Actions

    @objc private func seeAllTapped() {
        onSeeAllTapped?()
    }

    @objc private func addTapped() {

        let addVC = AddTransactionViewController()

        addVC.onSave = { [weak self] in
            self?.viewModel.loadDashboard()
        }

        present(UINavigationController(rootViewController: addVC), animated: true)
    }
}
