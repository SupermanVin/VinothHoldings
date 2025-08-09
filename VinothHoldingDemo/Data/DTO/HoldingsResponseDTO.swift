import Foundation

// Matches the API shape: { "data": { "userHolding": [ ... ] } }
struct HoldingsResponseDTO: Decodable {
    let data: DataDTO
    
    struct DataDTO: Decodable {
        let userHolding: [HoldingDTO]
    }
}

struct HoldingDTO: Decodable {
    let symbol: String
    let quantity: Double
    let ltp: Double
    let avgPrice: Double
    let close: Double
}
