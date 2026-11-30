//
//  PreferencesService.swift
//  PersonalExpenseTracker
//
//  Created by Sandaru Abenayake on 2026-12-01.
//

import Foundation

final class PreferencesService {

    static let shared = PreferencesService()

    private let defaults = UserDefaults.standard

    private init() {}

    var currency: String {
        get {
            defaults.string(forKey: "currency") ?? "LKR"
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
}

