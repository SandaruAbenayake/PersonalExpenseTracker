//
//  SettingsViewController.swift
//  PersonalExpenseTracker
//

import UIKit

class SettingsViewController: UIViewController {

    // MARK: - Model

    private enum Row {
        case name
        case currency
        case darkMode
        case export
        case deleteAll
        case version
    }

    private struct Section {
        let title: String
        let rows: [Row]
    }

    private let sections: [Section] = [
        Section(title: "Profile", rows: [.name]),
        Section(title: "Preferences", rows: [.currency, .darkMode]),
        Section(title: "Data", rows: [.export, .deleteAll]),
        Section(title: "About", rows: [.version])
    ]

    private let tableView = UITableView(frame: .zero, style: .insetGrouped)
    private let cellIdentifier = "SettingsCell"

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()

        title = "Settings"
        view.backgroundColor = .systemGroupedBackground

        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: cellIdentifier)

        view.addSubview(tableView)

        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        tableView.reloadData()
    }

    // MARK: - Actions

    private func promptName() {

        let alert = UIAlertController(
            title: "Your Name",
            message: "Shown in the dashboard greeting.",
            preferredStyle: .alert
        )

        alert.addTextField { field in
            field.text = PreferencesService.shared.userName
            field.placeholder = "Name"
            field.autocapitalizationType = .words
        }

        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Save", style: .default) { [weak self, weak alert] _ in
            let text = alert?.textFields?.first?.text ?? ""
            PreferencesService.shared.userName = text.trimmingCharacters(in: .whitespacesAndNewlines)
            self?.tableView.reloadData()
        })

        present(alert, animated: true)
    }

    private func chooseCurrency() {

        let sheet = UIAlertController(title: "Currency", message: nil, preferredStyle: .actionSheet)

        for code in AppConstants.supportedCurrencies {
            sheet.addAction(UIAlertAction(title: code, style: .default) { [weak self] _ in
                PreferencesService.shared.currency = code
                self?.tableView.reloadData()
            })
        }

        sheet.addAction(UIAlertAction(title: "Cancel", style: .cancel))

        sheet.popoverPresentationController?.sourceView = view
        sheet.popoverPresentationController?.sourceRect = CGRect(
            x: view.bounds.midX,
            y: view.bounds.midY,
            width: 0,
            height: 0
        )

        present(sheet, animated: true)
    }

    @objc private func darkModeChanged(_ sender: UISwitch) {
        PreferencesService.shared.isDarkMode = sender.isOn
        PreferencesService.shared.applyAppearance()
    }

    private func exportCSV() {

        do {
            let transactions = try CoreDataService.shared.fetchTransactions()

            guard !transactions.isEmpty else {
                showAlert(title: "No Data", message: "There are no transactions to export yet.")
                return
            }

            let dateFormatter = ISO8601DateFormatter()
            dateFormatter.formatOptions = [.withFullDate]

            var csv = "Date,Title,Category,Type,Amount\n"

            for transaction in transactions {
                let safeTitle = transaction.title.replacingOccurrences(of: "\"", with: "\"\"")
                let date = dateFormatter.string(from: transaction.date)
                csv += "\(date),\"\(safeTitle)\",\(transaction.category.rawValue),\(transaction.type.rawValue),\(transaction.amount)\n"
            }

            let url = FileManager.default.temporaryDirectory.appendingPathComponent("transactions.csv")
            try csv.write(to: url, atomically: true, encoding: .utf8)

            let activityVC = UIActivityViewController(activityItems: [url], applicationActivities: nil)
            activityVC.popoverPresentationController?.sourceView = view
            present(activityVC, animated: true)

        } catch {
            showAlert(title: "Export Failed", message: error.localizedDescription)
        }
    }

    private func confirmDeleteAll() {

        let alert = UIAlertController(
            title: "Delete All Transactions?",
            message: "This permanently removes every transaction and cannot be undone.",
            preferredStyle: .alert
        )

        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Delete All", style: .destructive) { [weak self] _ in
            do {
                try CoreDataService.shared.deleteAllTransactions()
            } catch {
                self?.showAlert(title: "Error", message: error.localizedDescription)
            }
        })

        present(alert, animated: true)
    }
}

// MARK: - UITableViewDataSource & Delegate

extension SettingsViewController: UITableViewDataSource, UITableViewDelegate {

    func numberOfSections(in tableView: UITableView) -> Int {
        sections.count
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        sections[section].rows.count
    }

    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        sections[section].title
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {

        let cell = tableView.dequeueReusableCell(withIdentifier: cellIdentifier, for: indexPath)
        let preferences = PreferencesService.shared

        var content = UIListContentConfiguration.valueCell()
        cell.accessoryType = .none
        cell.accessoryView = nil
        cell.selectionStyle = .default

        switch sections[indexPath.section].rows[indexPath.row] {

        case .name:
            content.text = "Your Name"
            content.secondaryText = preferences.userName.isEmpty ? "Not set" : preferences.userName
            content.image = UIImage(systemName: "person.circle")
            cell.accessoryType = .disclosureIndicator

        case .currency:
            content.text = "Currency"
            content.secondaryText = preferences.currency
            content.image = UIImage(systemName: "banknote")
            cell.accessoryType = .disclosureIndicator

        case .darkMode:
            content.text = "Dark Mode"
            content.image = UIImage(systemName: "moon")

            let toggle = UISwitch()
            toggle.isOn = preferences.isDarkMode
            toggle.addTarget(self, action: #selector(darkModeChanged(_:)), for: .valueChanged)
            cell.accessoryView = toggle
            cell.selectionStyle = .none

        case .export:
            content.text = "Export Transactions (CSV)"
            content.image = UIImage(systemName: "square.and.arrow.up")

        case .deleteAll:
            content.text = "Delete All Transactions"
            content.textProperties.color = .systemRed
            content.image = UIImage(systemName: "trash")
            content.imageProperties.tintColor = .systemRed

        case .version:
            let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
            content.text = "Version"
            content.secondaryText = version
            content.image = UIImage(systemName: "info.circle")
            cell.selectionStyle = .none
        }

        cell.contentConfiguration = content
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {

        tableView.deselectRow(at: indexPath, animated: true)

        switch sections[indexPath.section].rows[indexPath.row] {
        case .name: promptName()
        case .currency: chooseCurrency()
        case .export: exportCSV()
        case .deleteAll: confirmDeleteAll()
        case .darkMode, .version: break
        }
    }
}
