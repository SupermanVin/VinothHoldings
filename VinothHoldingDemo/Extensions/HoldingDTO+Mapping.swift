import Foundation

extension HoldingDTO {
    func toDomain() -> Holding {
        Holding(symbol: symbol, quantity: quantity, ltp: ltp, avgPrice: avgPrice, close: close)
    }
}
