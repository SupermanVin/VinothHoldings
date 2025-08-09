import Foundation

final class PortfolioRepositoryImpl: PortfolioRepository {
    private let remote: PortfolioRemoteDataSource
    init(remote: PortfolioRemoteDataSource) { self.remote = remote }

    func fetchHoldings() async throws -> [Holding] {
        let dto = try await remote.getHoldings()
        return dto.data.userHolding.map {
            Holding(symbol: $0.symbol, quantity: $0.quantity, ltp: $0.ltp, avgPrice: $0.avgPrice, close: $0.close)
        }
    }
}
