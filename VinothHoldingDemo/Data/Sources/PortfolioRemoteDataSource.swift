import Foundation

final class PortfolioRemoteDataSource {
    private let http: HTTPClient
    init(http: HTTPClient) { self.http = http }

    func getHoldings() async throws -> HoldingsResponseDTO {
        let url = URL(string: APIConstants.holdingsURL)!
        return try await http.get(url)
    }
}
