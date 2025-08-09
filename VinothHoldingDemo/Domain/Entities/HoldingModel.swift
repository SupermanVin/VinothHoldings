import Foundation

struct Holding: Decodable {
    let symbol: String
    let quantity: Double
    let ltp: Double
    let avgPrice: Double
    let close: Double
}

struct HoldingsResponse: Decodable {
    let data: HoldingsData
}

struct HoldingsData: Decodable {
    let userHolding: [Holding]
}
