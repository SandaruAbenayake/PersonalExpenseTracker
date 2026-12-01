//
//  AnalyticsViewController.swift
//  PersonalExpenseTracker
//

import UIKit
import SwiftUI

class AnalyticsViewController: UIViewController {

    // MARK: - Properties

    private let viewModel = AnalyticsViewModel()

    private let scrollView = UIScrollView()
    private let contentStack = UIStackView()

    private let monthLabel = UILabel()
    private let incomeValueLabel = UILabel()
    private let expenseValueLabel = UILabel()
    private let balanceValueLabel = UILabel()

    private let topCategoryValueLabel = UILabel()
    private let dailyAverageValueLabel = UILabel()
    private let largestValueLabel = UILabel()
    private let savingsValueLabel = UILabel()

    private let typeControl = UISegmentedControl(items: ["Expenses", "Income"])
    private let trendTitleLabel = UILabel()
    private let breakdownStack = UIStackView()
    private let emptyLabel = UILabel()

    // SwiftUI charts hosted inside UIKit
    private let donutHost = UIHostingController(
        rootView: CategoryDonutChart(summaries: [], total: 0, title: "Spent")
    )
    private let trendHost = UIHostingController(
        rootView: TrendLineChart(points: [], color: .red)
    )
    private let monthlyHost = UIHostingController(
        rootView: MonthlyBarChart(entries: [])
    )

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = .systemGroupedBackground
        title = "Analytics"

        setupScrollView()
        setupMonthSelector()
        setupSummaryCard()
        setupInsights()
        setupTypeControl()
        setupCharts()
        setupBreakdown()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        viewModel.loadAnalytics()
        render()
    }

    // MARK: - Setup: Scroll View

    private func setupScrollView() {

        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.showsVerticalScrollIndicator = false
        view.addSubview(scrollView)

        contentStack.axis = .vertical
        contentStack.spacing = 20
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(contentStack)

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            contentStack.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor, constant: 16),
            contentStack.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor, constant: 20),
            contentStack.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor, constant: -20),
            contentStack.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor, constant: -24),
            contentStack.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor, constant: -40)
        ])
    }

    // MARK: - Setup: Month Selector

    private func setupMonthSelector() {

        let previousButton = makeChevronButton(symbol: "chevron.left") { [weak self] in
            self?.changeMonth(by: -1)
        }

        let nextButton = makeChevronButton(symbol: "chevron.right") { [weak self] in
            self?.changeMonth(by: 1)
        }

        monthLabel.font = .systemFont(ofSize: 18, weight: .bold)
        monthLabel.textAlignment = .center

        let row = UIStackView(arrangedSubviews: [previousButton, monthLabel, nextButton])
        row.axis = .horizontal
        row.alignment = .center

        contentStack.addArrangedSubview(row)
    }

    private func makeChevronButton(symbol: String, action: @escaping () -> Void) -> UIButton {

        let button = UIButton(type: .system)
        button.setImage(UIImage(systemName: symbol), for: .normal)
        button.tintColor = AppConstants.primaryColor
        button.addAction(UIAction { _ in action() }, for: .touchUpInside)
        button.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            button.widthAnchor.constraint(equalToConstant: 44),
            button.heightAnchor.constraint(equalToConstant: 44)
        ])

        return button
    }

    // MARK: - Setup: Summary Card

    private func setupSummaryCard() {

        let card = UIView()
        card.backgroundColor = .secondarySystemGroupedBackground
        card.layer.cornerRadius = 18

        let metrics = UIStackView(arrangedSubviews: [
            makeMetric(title: "Income", valueLabel: incomeValueLabel),
            makeMetric(title: "Expenses", valueLabel: expenseValueLabel),
            makeMetric(title: "Balance", valueLabel: balanceValueLabel)
        ])
        metrics.axis = .horizontal
        metrics.distribution = .fillEqually
        metrics.spacing = 8
        metrics.translatesAutoresizingMaskIntoConstraints = false

        card.addSubview(metrics)

        NSLayoutConstraint.activate([
            metrics.topAnchor.constraint(equalTo: card.topAnchor, constant: 16),
            metrics.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            metrics.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16),
            metrics.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -16)
        ])

        contentStack.addArrangedSubview(card)
    }

    private func makeMetric(title: String, valueLabel: UILabel) -> UIView {

        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = .systemFont(ofSize: 12, weight: .medium)
        titleLabel.textColor = .secondaryLabel

        valueLabel.font = .systemFont(ofSize: 13, weight: .bold)
        valueLabel.adjustsFontSizeToFitWidth = true
        valueLabel.minimumScaleFactor = 0.6
        valueLabel.numberOfLines = 1

        let stack = UIStackView(arrangedSubviews: [titleLabel, valueLabel])
        stack.axis = .vertical
        stack.spacing = 6
        return stack
    }

    // MARK: - Setup: Insight Cards

    private func setupInsights() {

        contentStack.addArrangedSubview(makeHeading("Insights"))

        let topCard = makeInsightCard(
            title: "Top Spending",
            symbol: "flame.fill",
            color: .systemOrange,
            valueLabel: topCategoryValueLabel
        )

        let averageCard = makeInsightCard(
            title: "Daily Average",
            symbol: "calendar",
            color: .systemBlue,
            valueLabel: dailyAverageValueLabel
        )

        let largestCard = makeInsightCard(
            title: "Biggest Expense",
            symbol: "arrow.up.right.circle.fill",
            color: .systemRed,
            valueLabel: largestValueLabel
        )

        let savingsCard = makeInsightCard(
            title: "Savings Rate",
            symbol: "leaf.fill",
            color: .systemGreen,
            valueLabel: savingsValueLabel
        )

        let rowOne = UIStackView(arrangedSubviews: [topCard, averageCard])
        rowOne.axis = .horizontal
        rowOne.spacing = 12
        rowOne.distribution = .fillEqually

        let rowTwo = UIStackView(arrangedSubviews: [largestCard, savingsCard])
        rowTwo.axis = .horizontal
        rowTwo.spacing = 12
        rowTwo.distribution = .fillEqually

        let grid = UIStackView(arrangedSubviews: [rowOne, rowTwo])
        grid.axis = .vertical
        grid.spacing = 12

        contentStack.addArrangedSubview(grid)
    }

    private func makeInsightCard(
        title: String,
        symbol: String,
        color: UIColor,
        valueLabel: UILabel
    ) -> UIView {

        let card = UIView()
        card.backgroundColor = .secondarySystemGroupedBackground
        card.layer.cornerRadius = 16

        let icon = UIImageView(image: UIImage(systemName: symbol))
        icon.tintColor = color
        icon.contentMode = .scaleAspectFit
        icon.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            icon.widthAnchor.constraint(equalToConstant: 24),
            icon.heightAnchor.constraint(equalToConstant: 24)
        ])

        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = .systemFont(ofSize: 12, weight: .medium)
        titleLabel.textColor = .secondaryLabel

        valueLabel.font = .systemFont(ofSize: 14, weight: .bold)
        valueLabel.numberOfLines = 2
        valueLabel.adjustsFontSizeToFitWidth = true
        valueLabel.minimumScaleFactor = 0.7

        let stack = UIStackView(arrangedSubviews: [icon, titleLabel, valueLabel])
        stack.axis = .vertical
        stack.alignment = .leading
        stack.spacing = 6
        stack.translatesAutoresizingMaskIntoConstraints = false

        card.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: card.topAnchor, constant: 14),
            stack.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 14),
            stack.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -14),
            stack.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -14)
        ])

        return card
    }

    private func makeHeading(_ text: String) -> UILabel {
        let label = UILabel()
        label.text = text
        label.font = .systemFont(ofSize: 19, weight: .bold)
        return label
    }

    // MARK: - Setup: Type Control

    private func setupTypeControl() {

        typeControl.selectedSegmentIndex = 0
        typeControl.addTarget(self, action: #selector(typeChanged), for: .valueChanged)

        contentStack.addArrangedSubview(typeControl)
    }

    // MARK: - Setup: Charts

    private func setupCharts() {

        let donutCard = makeChartCard(
            title: "Category Split",
            host: donutHost,
            height: 240
        )

        let trendCard = makeChartCard(
            title: "Running Total",
            titleLabel: trendTitleLabel,
            host: trendHost,
            height: 220
        )

        let monthlyCard = makeChartCard(
            title: "Income vs Expenses (6 months)",
            host: monthlyHost,
            height: 240
        )

        contentStack.addArrangedSubview(donutCard)
        contentStack.addArrangedSubview(trendCard)
        contentStack.addArrangedSubview(monthlyCard)
    }

    private func makeChartCard<Content: View>(
        title: String,
        titleLabel: UILabel? = nil,
        host: UIHostingController<Content>,
        height: CGFloat
    ) -> UIView {

        let card = UIView()
        card.backgroundColor = .secondarySystemGroupedBackground
        card.layer.cornerRadius = 18

        let label = titleLabel ?? UILabel()
        label.text = title
        label.font = .systemFont(ofSize: 16, weight: .semibold)

        addChild(host)
        host.view.backgroundColor = .clear
        host.view.translatesAutoresizingMaskIntoConstraints = false

        let stack = UIStackView(arrangedSubviews: [label, host.view])
        stack.axis = .vertical
        stack.spacing = 8
        stack.translatesAutoresizingMaskIntoConstraints = false

        card.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: card.topAnchor, constant: 16),
            stack.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16),
            stack.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -16),

            host.view.heightAnchor.constraint(equalToConstant: height)
        ])

        host.didMove(toParent: self)

        return card
    }

    // MARK: - Setup: Breakdown List

    private func setupBreakdown() {

        contentStack.addArrangedSubview(makeHeading("Breakdown by Category"))

        breakdownStack.axis = .vertical
        breakdownStack.spacing = 12

        emptyLabel.font = .systemFont(ofSize: 14)
        emptyLabel.textColor = .secondaryLabel
        emptyLabel.textAlignment = .center
        emptyLabel.numberOfLines = 0
        emptyLabel.isHidden = true

        contentStack.addArrangedSubview(breakdownStack)
        contentStack.addArrangedSubview(emptyLabel)
    }

    // MARK: - Render

    private func render() {

        monthLabel.text = viewModel.monthTitle

        incomeValueLabel.text = viewModel.totalIncome.asMoney
        incomeValueLabel.textColor = .systemGreen

        expenseValueLabel.text = viewModel.totalExpenses.asMoney
        expenseValueLabel.textColor = .systemRed

        balanceValueLabel.text = viewModel.balance.asMoney
        balanceValueLabel.textColor = viewModel.balance >= 0 ? .systemGreen : .systemRed

        renderInsights()
        renderCharts()
        rebuildBreakdown()
    }

    private func renderInsights() {

        if let top = viewModel.topExpenseCategory {
            topCategoryValueLabel.text = "\(top.category.rawValue)\n\(top.total.asMoney)"
        } else {
            topCategoryValueLabel.text = "—"
        }

        dailyAverageValueLabel.text = viewModel.averageDailyExpense.asMoney

        if let largest = viewModel.largestExpense {
            largestValueLabel.text = "\(largest.title)\n\(largest.amount.asMoney)"
        } else {
            largestValueLabel.text = "—"
        }

        if let rate = viewModel.savingsRate {
            savingsValueLabel.text = "\(Int((rate * 100).rounded()))%"
            savingsValueLabel.textColor = rate >= 0 ? .systemGreen : .systemRed
        } else {
            savingsValueLabel.text = "—"
            savingsValueLabel.textColor = .label
        }
    }

    private func renderCharts() {

        let isExpense = viewModel.selectedType == .expense

        let summaries = viewModel.categorySummaries
        let total = summaries.reduce(0) { $0 + $1.total }

        donutHost.rootView = CategoryDonutChart(
            summaries: summaries,
            total: total,
            title: isExpense ? "Spent" : "Earned"
        )

        trendHost.rootView = TrendLineChart(
            points: viewModel.trendPoints,
            color: Color(uiColor: isExpense ? .systemRed : .systemGreen)
        )

        trendTitleLabel.text = isExpense
            ? "Spending Trend (running total)"
            : "Income Trend (running total)"

        monthlyHost.rootView = MonthlyBarChart(entries: viewModel.monthlyComparison)
    }

    private func rebuildBreakdown() {

        breakdownStack.arrangedSubviews.forEach { $0.removeFromSuperview() }

        let summaries = viewModel.categorySummaries
        let noun = viewModel.selectedType == .expense ? "expenses" : "income"

        emptyLabel.text = "No \(noun) recorded this month."
        emptyLabel.isHidden = !summaries.isEmpty

        for summary in summaries {
            breakdownStack.addArrangedSubview(makeBreakdownRow(summary))
        }
    }

    private func makeBreakdownRow(_ summary: CategorySummary) -> UIView {

        let color = summary.category.color

        let card = UIView()
        card.backgroundColor = .secondarySystemGroupedBackground
        card.layer.cornerRadius = 14

        let icon = UIImageView(image: UIImage(systemName: summary.category.icon))
        icon.tintColor = color
        icon.backgroundColor = color.withAlphaComponent(0.15)
        icon.contentMode = .center
        icon.layer.cornerRadius = 18
        icon.clipsToBounds = true
        icon.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            icon.widthAnchor.constraint(equalToConstant: 36),
            icon.heightAnchor.constraint(equalToConstant: 36)
        ])

        let nameLabel = UILabel()
        nameLabel.text = summary.category.rawValue
        nameLabel.font = .systemFont(ofSize: 15, weight: .semibold)

        let amountLabel = UILabel()
        amountLabel.text = summary.total.asMoney
        amountLabel.font = .systemFont(ofSize: 14, weight: .bold)
        amountLabel.textAlignment = .right
        amountLabel.setContentHuggingPriority(.required, for: .horizontal)

        let topRow = UIStackView(arrangedSubviews: [icon, nameLabel, amountLabel])
        topRow.axis = .horizontal
        topRow.alignment = .center
        topRow.spacing = 12

        let progress = UIProgressView(progressViewStyle: .default)
        progress.progress = Float(summary.percentage)
        progress.progressTintColor = color
        progress.trackTintColor = color.withAlphaComponent(0.15)

        let percentLabel = UILabel()
        percentLabel.text = "\(Int((summary.percentage * 100).rounded()))%"
        percentLabel.font = .systemFont(ofSize: 12, weight: .medium)
        percentLabel.textColor = .secondaryLabel
        percentLabel.setContentHuggingPriority(.required, for: .horizontal)

        let bottomRow = UIStackView(arrangedSubviews: [progress, percentLabel])
        bottomRow.axis = .horizontal
        bottomRow.alignment = .center
        bottomRow.spacing = 10

        let stack = UIStackView(arrangedSubviews: [topRow, bottomRow])
        stack.axis = .vertical
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false

        card.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: card.topAnchor, constant: 14),
            stack.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 14),
            stack.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -14),
            stack.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -14)
        ])

        return card
    }

    // MARK: - Actions

    private func changeMonth(by value: Int) {
        viewModel.changeMonth(by: value)
        render()
    }

    @objc private func typeChanged() {
        viewModel.selectedType = typeControl.selectedSegmentIndex == 0 ? .expense : .income
        renderCharts()
        rebuildBreakdown()
    }
}
