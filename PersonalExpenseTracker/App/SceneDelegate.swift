//
//  SceneDelegate.swift
//  PersonalExpenseTracker
//

import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?

    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {

        guard let windowScene = scene as? UIWindowScene else {
            return
        }

        let window = UIWindow(windowScene: windowScene)

        window.rootViewController = MainTabBarController()
        window.overrideUserInterfaceStyle =
            PreferencesService.shared.isDarkMode ? .dark : .unspecified

        self.window = window

        window.makeKeyAndVisible()
    }
}
