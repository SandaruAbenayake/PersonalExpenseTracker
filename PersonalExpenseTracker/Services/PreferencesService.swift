//
//  PreferencesService.swift
//  PersonalExpenseTracker
//

import UIKit

final class PreferencesService {

    static let shared = PreferencesService()

    private let defaults = UserDefaults.standard

    private init() {}

    var userName: String {
        get {
            defaults.string(forKey: "userName") ?? ""
        }
        set {
            defaults.set(newValue, forKey: "userName")
        }
    }

    var currency: String {
        get {
            defaults.string(forKey: "currency") ?? AppConstants.defaultCurrency
        }
        set {
            defaults.set(newValue, forKey: "currency")
        }
    }

    var isDarkMode: Bool {
        get {
            defaults.bool(forKey: "isDarkMode")
        }
        set {
            defaults.set(newValue, forKey: "isDarkMode")
        }
    }

    func applyAppearance() {
        for scene in UIApplication.shared.connectedScenes {
            guard let windowScene = scene as? UIWindowScene else { continue }

            for window in windowScene.windows {
                window.overrideUserInterfaceStyle =
                    isDarkMode ? .dark : .unspecified
            }
        }
    }
}
