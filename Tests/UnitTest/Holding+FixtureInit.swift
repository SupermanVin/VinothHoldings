@testable import VinothHoldingDemo
import Foundation

private func toDouble(_ any: Any?) -> Double? {
    switch any {
    case let d as Double:   return d
    case let i as Int:      return Double(i)
    case let n as NSNumber: return n.doubleValue
    case let s as String:   return Double(s)
    default:                return nil
    }
}

extension Holding {
    // tolerant initializer for tests
    init?(json: [String: Any]) {
        guard
            let symbol   = json["symbol"] as? String,
            let quantity = toDouble(json["quantity"]),
            let ltp      = toDouble(json["ltp"]),
            let avgPrice = toDouble(json["avgPrice"]),
            let close    = toDouble(json["close"])
        else { return nil }

        self.init(symbol: symbol, quantity: quantity, ltp: ltp, avgPrice: avgPrice, close: close)
    }
}
