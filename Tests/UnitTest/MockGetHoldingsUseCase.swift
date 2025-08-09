import Foundation
@testable import VinothHoldingDemo

final class MockGetHoldingsUseCase: GetHoldingsUseCaseType {
     var result: Result<[Holding], Error> = .success([])
    func execute() async throws -> [Holding] { try result.get() }
}

@MainActor
func test_probe() async {
    let mock = MockGetHoldingsUseCase()
    mock.result = .success([Holding(symbol:"AAPL", quantity:1, ltp:1, avgPrice:1, close:1)])
    let vm = HoldingsViewModel(getHoldings: mock)
    await vm.fetchHoldings()
}
