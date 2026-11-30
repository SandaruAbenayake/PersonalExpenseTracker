//
//  DashboardViewController.swift
//  PersonalExpenseTracker
//
//  Created by Sandaru Abenayake on 2026-12-01.
//


import UIKit

class DashboardViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = .systemGroupedBackground
        title = "Dashboard"

        let label = UILabel()
        label.text = "Personal Expense Tracker"
        label.font = .systemFont(
            ofSize: 24,
            weight: .bold
        )
        label.textAlignment = .center

        label.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(label)

        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(
                equalTo: view.centerXAnchor
            ),
            label.centerYAnchor.constraint(
                equalTo: view.centerYAnchor
            )
        ])
    }
}
