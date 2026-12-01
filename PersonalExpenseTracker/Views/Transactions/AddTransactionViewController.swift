//
//  AddTransactionViewController.swift
//  PersonalExpenseTracker
//

import UIKit

/// Used for both adding a new transaction and editing an existing one.
class AddTransactionViewController: UIViewController {

    // MARK: - Properties

    var onSave: (() -> Void)?

    private let viewModel = TransactionViewModel()
    private let editingTransaction: Transaction?
    private var selectedCategory: TransactionCategory

    private let scrollView = UIScrollView()
    private let stack = UIStackView()

    private let typeControl = UISegmentedControl(
        items: TransactionType.allCases.map { $0.title }
    )
    private let amountField = UITextField()
    private let titleField = UITextField()
    private let categoryButton = UIButton(type: .system)
    private let datePicker = UIDatePicker()
    private let saveButton = UIButton(type: .system)

    private var currentType: TransactionType {
        TransactionType.allCases[typeControl.selectedSegmentIndex]
    }

    // MARK: - Init

    init(transaction: Transaction? = nil) {
        self.editingTransaction = transaction
        self.selectedCategory = transaction?.category
            ?? TransactionCategory.defaultCategory(for: .expense)

        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = .systemGroupedBackground
        title = editingTransaction == nil ? "Add Transaction" : "Edit Transaction"

        navigationItem.leftBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .cancel,
            target: self,
            action: #selector(cancelTapped)
        )

        viewModel.onError = { [weak self] message in
            self?.showAlert(title: "Save Failed", message: message)
        }

        setupLayout()
        populateIfEditing()
        rebuildCategoryMenu()

        let tap = UITapGestureRecognizer(target: view, action: #selector(UIView.endEditing(_:)))
        tap.cancelsTouchesInView = false
        view.addGestureRecognizer(tap)
    }

    // MARK: - Layout

    private func setupLayout() {

        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.keyboardDismissMode = .interactive
        view.addSubview(scrollView)

        stack.axis = .vertical
        stack.spacing = 20
        stack.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(stack)

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            stack.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor, constant: 20),
            stack.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor, constant: -20),
            stack.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor, constant: -20),
            stack.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor, constant: -40)
        ])

        // Type
        let initialType = editingTransaction?.type ?? .expense
        typeControl.selectedSegmentIndex = TransactionType.allCases.firstIndex(of: initialType) ?? 1
        typeControl.addTarget(self, action: #selector(typeChanged), for: .valueChanged)

        // Fields
        configureField(amountField, placeholder: "0.00", height: 64, font: .systemFont(ofSize: 28, weight: .bold))
        amountField.keyboardType = .decimalPad

        configureField(titleField, placeholder: "e.g. Grocery shopping", height: 52, font: .systemFont(ofSize: 16))
        titleField.autocapitalizationType = .sentences

        // Date
        datePicker.datePickerMode = .date
        datePicker.preferredDatePickerStyle = .compact

        // Save button
        var config = UIButton.Configuration.filled()
        config.title = "Save Transaction"
        config.baseBackgroundColor = AppConstants.primaryColor
        config.baseForegroundColor = .white
        config.cornerStyle = .large
        saveButton.configuration = config
        saveButton.addTarget(self, action: #selector(saveTapped), for: .touchUpInside)
        saveButton.heightAnchor.constraint(equalToConstant: 54).isActive = true

        // Assemble
        stack.addArrangedSubview(typeControl)
        stack.addArrangedSubview(makeSection(title: "Amount", content: amountField))
        stack.addArrangedSubview(makeSection(title: "Title", content: titleField))
        stack.addArrangedSubview(makeRow(title: "Category", control: categoryButton))
        stack.addArrangedSubview(makeRow(title: "Date", control: datePicker))
        stack.addArrangedSubview(saveButton)
    }

    private func configureField(_ field: UITextField, placeholder: String, height: CGFloat, font: UIFont) {
        field.placeholder = placeholder
        field.font = font
        field.borderStyle = .none
        field.backgroundColor = .secondarySystemGroupedBackground
        field.layer.cornerRadius = 12
        field.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 14, height: 1))
        field.leftViewMode = .always
        field.clearButtonMode = .whileEditing
        field.heightAnchor.constraint(equalToConstant: height).isActive = true
    }

    private func makeSection(title: String, content: UIView) -> UIView {
        let label = UILabel()
        label.text = title
        label.font = .systemFont(ofSize: 13, weight: .semibold)
        label.textColor = .secondaryLabel

        let section = UIStackView(arrangedSubviews: [label, content])
        section.axis = .vertical
        section.spacing = 8
        return section
    }

    private func makeRow(title: String, control: UIView) -> UIView {
        let container = UIView()
        container.backgroundColor = .secondarySystemGroupedBackground
        container.layer.cornerRadius = 12

        let label = UILabel()
        label.text = title
        label.font = .systemFont(ofSize: 16)
        label.setContentHuggingPriority(.required, for: .horizontal)

        control.setContentHuggingPriority(.required, for: .horizontal)

        let spacer = UIView()
        spacer.setContentHuggingPriority(.defaultLow, for: .horizontal)

        let row = UIStackView(arrangedSubviews: [label, spacer, control])
        row.axis = .horizontal
        row.alignment = .center
        row.translatesAutoresizingMaskIntoConstraints = false

        container.addSubview(row)

        NSLayoutConstraint.activate([
            row.topAnchor.constraint(equalTo: container.topAnchor, constant: 8),
            row.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -8),
            row.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 14),
            row.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -10),
            container.heightAnchor.constraint(greaterThanOrEqualToConstant: 52)
        ])

        return container
    }

    // MARK: - Data

    private func populateIfEditing() {
        guard let transaction = editingTransaction else { return }
        amountField.text = String(format: "%.2f", transaction.amount)
        titleField.text = transaction.title
        datePicker.date = transaction.date
    }

    private func rebuildCategoryMenu() {

        let actions = TransactionCategory.categories(for: currentType).map { category in
            UIAction(
                title: category.rawValue,
                image: UIImage(systemName: category.icon),
                state: category == selectedCategory ? .on : .off
            ) { [weak self] _ in
                self?.selectedCategory = category
                self?.rebuildCategoryMenu()
            }
        }

        var config = UIButton.Configuration.plain()
        config.title = selectedCategory.rawValue
        config.image = UIImage(systemName: selectedCategory.icon)
        config.imagePadding = 6
        config.baseForegroundColor = AppConstants.primaryColor

        categoryButton.configuration = config
        categoryButton.menu = UIMenu(children: actions)
        categoryButton.showsMenuAsPrimaryAction = true
    }

    // MARK: - Actions

    @objc private func typeChanged() {
        if selectedCategory.type != currentType {
            selectedCategory = TransactionCategory.defaultCategory(for: currentType)
        }
        rebuildCategoryMenu()
    }

    @objc private func cancelTapped() {
        dismiss(animated: true)
    }

    @objc private func saveTapped() {
        view.endEditing(true)

        let titleText = (titleField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        guard !titleText.isEmpty else {
            showAlert(title: "Missing Title", message: "Please enter a title for this transaction.")
            return
        }

        let amountText = (amountField.text ?? "").replacingOccurrences(of: ",", with: ".")
        guard let amount = Double(amountText), amount > 0 else {
            showAlert(title: "Invalid Amount", message: "Please enter an amount greater than zero.")
            return
        }

        let transaction = Transaction(
            id: editingTransaction?.id ?? UUID(),
            title: titleText,
            amount: amount,
            category: selectedCategory,
            date: datePicker.date,
            type: currentType
        )

        let success = editingTransaction == nil
            ? viewModel.addTransaction(transaction)
            : viewModel.updateTransaction(transaction)

        if success {
            onSave?()
            dismiss(animated: true)
        }
    }
}
