//
//  MainTabBarController.swift
//  PersonalExpenseTracker
//
//  Created by Sandaru Abenayake on 2026-12-01.
//


import UIKit

class MainTabBarController: UITabBarController {

    override func viewDidLoad() {
        super.viewDidLoad()
        setupTabs()
    }

    // MARK: - Setup Tabs

    private func setupTabs() {

        // 1. Dashboard
        let dashboard = UINavigationController(
            rootViewController: DashboardViewController()
        )

        dashboard.tabBarItem = UITabBarItem(
            title: "Home",
            image: UIImage(systemName: "house"),
            selectedImage: UIImage(systemName: "house.fill")
        )

        // 2. Transactions
        let transactions = UINavigationController(
            rootViewController: TransactionListViewController()
        )

        transactions.tabBarItem = UITabBarItem(
            title: "Transactions",
            image: UIImage(systemName: "list.bullet"),
            selectedImage: UIImage(systemName: "list.bullet")
        )

        // 3. Analytics
        let analytics = UINavigationController(
            rootViewController: AnalyticsViewController()
        )

        analytics.tabBarItem = UITabBarItem(
            title: "Analytics",
            image: UIImage(systemName: "chart.pie"),
            selectedImage: UIImage(systemName: "chart.pie.fill")
        )

        // 4. Settings
        let settings = UINavigationController(
            rootViewController: SettingsViewController()
        )

        settings.tabBarItem = UITabBarItem(
            title: "Settings",
            image: UIImage(systemName: "gearshape"),
            selectedImage: UIImage(systemName: "gearshape.fill")
        )

        // Add all tabs
        viewControllers = [
            dashboard,
            transactions,
            analytics,
            settings
        ]

        selectedIndex = 0

        // Tab Bar Appearance
        tabBar.tintColor = .systemBlue
        tabBar.backgroundColor = .systemBackground
    }
}
