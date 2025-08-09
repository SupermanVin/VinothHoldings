import Foundation

enum CurrencyFormatter {
    static func inr(_ value: Double) -> String {
        let f = NumberFormatter()
        f.numberStyle = .currency
        f.currencySymbol = "₹"
        f.maximumFractionDigits = 2
        return f.string(from: NSNumber(value: value)) ?? "₹0.00"
    }
}
