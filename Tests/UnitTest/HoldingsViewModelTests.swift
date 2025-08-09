import XCTest
@testable import VinothHoldingDemo

final class HoldingsViewModelTests: XCTestCase {
    
    func test_positive_updatesProperties() async {
        let uc = FixtureGetHoldingsUseCase(fixtureName: "PositiveHolding")
        let vm = HoldingsViewModel(getHoldings: uc)
        
        await vm.fetchHoldings()
 
        let timeout = Date().addingTimeInterval(1.0)
        while vm.holdings.isEmpty && Date() < timeout {
            await Task.yield()
            try? await Task.sleep(nanoseconds: 20_000_000)
        }
        
        XCTAssertEqual(vm.holdings.count, 25)
        XCTAssertEqual(vm.currentValue,    2_979_507.00, accuracy: 0.01)
        XCTAssertEqual(vm.totalInvestment, 2_906_545.95, accuracy: 0.01)
        XCTAssertEqual(vm.totalPNL,           72_961.05, accuracy: 0.01)
        XCTAssertEqual(vm.todaysPNL,         -31_841.15, accuracy: 0.01)
    }
    
    func test_fetchHoldings_failure_resetsProperties() async {
        let mock = MockGetHoldingsUseCase()
        mock.result = .failure(NSError(domain: "Test", code: 1))
        let vm =  HoldingsViewModel(getHoldings: mock)
        
        await vm.fetchHoldings()
        
        XCTAssertTrue(vm.holdings.isEmpty)
        XCTAssertEqual(vm.currentValue, 0)
        XCTAssertEqual(vm.totalInvestment, 0)
        XCTAssertEqual(vm.totalPNL, 0)
        XCTAssertEqual(vm.todaysPNL, 0)
    }
    
    // MARK: - Negative: empty data
    func test_negative_empty_resetsProperties() async {
        let uc = FixtureGetHoldingsUseCase(fixtureName: "NegativeHolding")
        let vm = HoldingsViewModel(getHoldings: uc)
        await vm.fetchHoldings()
         XCTAssertTrue(vm.holdings.isEmpty)
        XCTAssertEqual(vm.currentValue, 0, accuracy: 0.0001)
        XCTAssertEqual(vm.totalInvestment, 0, accuracy: 0.0001)
        XCTAssertEqual(vm.totalPNL, 0, accuracy: 0.0001)
        XCTAssertEqual(vm.todaysPNL, 0, accuracy: 0.0001)
    }
    
    // MARK: - Negative: use case throws -> resets to zero
    func test_negative_error_resetsProperties() async {
        struct FailingUC: GetHoldingsUseCaseType {
            func execute() async throws -> [Holding] { throw NSError(domain: "Test", code: 1) }
        }
        let vm = HoldingsViewModel(getHoldings: FailingUC())
        await vm.fetchHoldings()
        XCTAssertTrue(vm.holdings.isEmpty)
        XCTAssertEqual(vm.currentValue, 0, accuracy: 0.0001)
        XCTAssertEqual(vm.totalInvestment, 0, accuracy: 0.0001)
        XCTAssertEqual(vm.totalPNL, 0, accuracy: 0.0001)
        XCTAssertEqual(vm.todaysPNL, 0, accuracy: 0.0001)
    }
}
