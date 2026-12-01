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
        let dashboardVC = DashboardViewController()

        // "See All" button jumps to the Transactions tab
        dashboardVC.onSeeAllTapped = { [weak self] in
            self?.selectedIndex = 1
        }

        let dashboard = UINavigationController(
            rootViewController: dashboardVC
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

        transactions.navigationBar.prefersLargeTitles = true

        transactions.tabBarItem = UITabBarItem(
            title: "Transactions",
            image: UIImage(systemName: "list.bullet.rectangle"),
            selectedImage: UIImage(systemName: "list.bullet.rectangle.fill")
        )

        // 3. Analytics
        let analytics = UINavigationController(
            rootViewController: AnalyticsViewController()
        )

        analytics.navigationBar.prefersLargeTitles = true

        analytics.tabBarItem = UITabBarItem(
            title: "Analytics",
            image: UIImage(systemName: "chart.pie"),
            selectedImage: UIImage(systemName: "chart.pie.fill")
        )

        // 4. Settings
        let settings = UINavigationController(
            rootViewController: SettingsViewController()
        )

        settings.navigationBar.prefersLargeTitles = true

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
        tabBar.tintColor = AppConstants.primaryColor
        tabBar.backgroundColor = .systemBackground
    }
}
