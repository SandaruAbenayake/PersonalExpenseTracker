//
//  TransactionListViewController.swift
//  PersonalExpenseTracker
//

import UIKit

class TransactionListViewController: UIViewController {

    // MARK: - Properties

    private let viewModel = TransactionViewModel()

    private var displayed: [Transaction] = []
    private var selectedFilter: TransactionFilter = .all
    private var searchText = ""

    private let segmentedControl = UISegmentedControl(
        items: TransactionFilter.allCases.map { $0.title }
    )
    private let tableView = UITableView(frame: .zero, style: .plain)
    private let emptyLabel = UILabel()
    private let searchController = UISearchController(searchResultsController: nil)

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = .systemGroupedBackground
        title = "Transactions"

        navigationItem.rightBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .add,
            target: self,
            action: #selector(addTapped)
        )

        setupSearch()
        setupSegmentedControl()
        setupTableView()

        viewModel.onDataUpdated = { [weak self] in
            self?.applyFilters()
        }

        viewModel.onError = { [weak self] message in
            self?.showAlert(title: "Error", message: message)
        }
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        viewModel.loadTransactions()
    }

    // MARK: - Setup

    private func setupSearch() {
        searchController.searchResultsUpdater = self
        searchController.obscuresBackgroundDuringPresentation = false
        searchController.searchBar.placeholder = "Search title or category"

        navigationItem.searchController = searchController
        navigationItem.hidesSearchBarWhenScrolling = false
        definesPresentationContext = true
    }

    private func setupSegmentedControl() {
        segmentedControl.selectedSegmentIndex = 0
        segmentedControl.translatesAutoresizingMaskIntoConstraints = false
        segmentedControl.addTarget(self, action: #selector(filterChanged), for: .valueChanged)

        view.addSubview(segmentedControl)

        NSLayoutConstraint.activate([
            segmentedControl.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),
            segmentedControl.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            segmentedControl.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16)
        ])
    }

    private func setupTableView() {
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.backgroundColor = .clear
        tableView.separatorStyle = .none
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 72
        tableView.keyboardDismissMode = .onDrag
        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(TransactionCell.self, forCellReuseIdentifier: TransactionCell.reuseIdentifier)

        emptyLabel.font = .systemFont(ofSize: 15)
        emptyLabel.textColor = .secondaryLabel
        emptyLabel.textAlignment = .center
        emptyLabel.numberOfLines = 0
        tableView.backgroundView = emptyLabel

        view.addSubview(tableView)

        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: segmentedControl.bottomAnchor, constant: 8),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    // MARK: - Data

    private func applyFilters() {

        displayed = viewModel.filtered(by: selectedFilter, searchText: searchText)
        tableView.reloadData()

        emptyLabel.isHidden = !displayed.isEmpty
        emptyLabel.text = searchText.isEmpty
            ? "No transactions yet.\nTap + to add one."
            : "No matching transactions."
    }

    // MARK: - Actions

    @objc private func addTapped() {
        presentForm(editing: nil)
    }

    @objc private func filterChanged() {
        selectedFilter = TransactionFilter(rawValue: segmentedControl.selectedSegmentIndex) ?? .all
        applyFilters()
    }

    private func presentForm(editing transaction: Transaction?) {

        let formVC = AddTransactionViewController(transaction: transaction)

        formVC.onSave = { [weak self] in
            self?.viewModel.loadTransactions()
        }

        present(UINavigationController(rootViewController: formVC), animated: true)
    }
}

// MARK: - UISearchResultsUpdating

extension TransactionListViewController: UISearchResultsUpdating {

    func updateSearchResults(for searchController: UISearchController) {
        searchText = searchController.searchBar.text ?? ""
        applyFilters()
    }
}

// MARK: - UITableViewDataSource & Delegate

extension TransactionListViewController: UITableViewDataSource, UITableViewDelegate {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        displayed.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {

        guard let cell = tableView.dequeueReusableCell(
            withIdentifier: TransactionCell.reuseIdentifier,
            for: indexPath
        ) as? TransactionCell else {
            return UITableViewCell()
        }

        cell.configure(with: displayed[indexPath.row])
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        presentForm(editing: displayed[indexPath.row])
    }

    func tableView(
        _ tableView: UITableView,
        trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath
    ) -> UISwipeActionsConfiguration? {

        let transaction = displayed[indexPath.row]

        let deleteAction = UIContextualAction(style: .destructive, title: "Delete") { [weak self] _, _, completion in
            let success = self?.viewModel.deleteTransaction(id: transaction.id) ?? false
            completion(success)
        }
        deleteAction.image = UIImage(systemName: "trash")

        return UISwipeActionsConfiguration(actions: [deleteAction])
    }
}
