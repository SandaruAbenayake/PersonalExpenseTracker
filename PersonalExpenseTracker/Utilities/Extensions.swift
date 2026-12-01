//
//  Extensions.swift
//  PersonalExpenseTracker
//

import UIKit

// MARK: - Money

extension Double {

    func formattedCurrency(
        currency: String = "LKR"
    ) -> String {

        let formatter = NumberFormatter()

        formatter.numberStyle = .currency
        formatter.currencyCode = currency
        formatter.maximumFractionDigits = 2
        formatter.minimumFractionDigits = 2

        return formatter.string(from: NSNumber(value: self))
            ?? "\(currency) \(self)"
    }

    /// Formats using the currency chosen in Settings.
    var asMoney: String {
        formattedCurrency(currency: PreferencesService.shared.currency)
    }
}

// MARK: - Dates

extension Date {

    var shortDisplay: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter.string(from: self)
    }

    var monthYearDisplay: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "LLLL yyyy"
        return formatter.string(from: self)
    }

    var startOfMonth: Date {
        let calendar = Calendar.current
        return calendar.date(
            from: calendar.dateComponents([.year, .month], from: self)
        ) ?? self
    }

    func isInSameMonth(as other: Date) -> Bool {
        Calendar.current.isDate(self, equalTo: other, toGranularity: .month)
    }
}

// MARK: - Alerts

extension UIViewController {

    func showAlert(title: String, message: String) {
        let alert = UIAlertController(
            title: title,
            message: message,
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
