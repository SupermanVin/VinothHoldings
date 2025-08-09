import Foundation
protocol GetHoldingsUseCaseType {
    func execute() async throws -> [Holding]
}

struct GetHoldingsUseCase: GetHoldingsUseCaseType {
    let repo: PortfolioRepository
    func execute() async throws -> [Holding] {
        try await repo.fetchHoldings()
    }
}
