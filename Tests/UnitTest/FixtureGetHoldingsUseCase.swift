@testable import VinothHoldingDemo
import Foundation

final class FixtureGetHoldingsUseCase: GetHoldingsUseCaseType {
    private let fixtureName: String
    init(fixtureName: String) { self.fixtureName = fixtureName }

    func execute() async throws -> [Holding] {
        let root = TestJSON.dict(fixtureName)
        let arr = ((root["data"] as? [String: Any])?["userHolding"] as? [[String: Any]]) ?? []
        return arr.compactMap(Holding.init(json:))
    }
}
