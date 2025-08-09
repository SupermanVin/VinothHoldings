import Foundation

protocol PortfolioRepository {
    func fetchHoldings() async throws -> [Holding]
}
