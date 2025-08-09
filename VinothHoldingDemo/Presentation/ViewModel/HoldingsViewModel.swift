import Foundation
import Foundation


final class HoldingsViewModel {

    // Injected
    private let getHoldings: GetHoldingsUseCaseType

    init(getHoldings: GetHoldingsUseCaseType) {
        self.getHoldings = getHoldings
    }

    // MARK: - State
    private(set) var holdings: [Holding] = []
    private(set) var currentValue: Double = 0
    private(set) var totalInvestment: Double = 0
    private(set) var totalPNL: Double = 0
    private(set) var todaysPNL: Double = 0
    var onDataUpdated: (() -> Void)?

    // MARK: - API

    func fetchHoldings() async {
        Task {
            do {
                let list = try await getHoldings.execute()
                await MainActor.run {
                    self.holdings = list
                    self.calculateSummary()
                    self.onDataUpdated?()
                }
            } catch {
                holdings = []; currentValue = 0; totalInvestment = 0; totalPNL = 0; todaysPNL = 0
                debugPrint("Fetch error: \(error)")
            }
        }
    }
    // MARK: - Summary Calculations
    private func calculateSummary() {
        currentValue     = holdings.reduce(0) { $0 + ($1.ltp * $1.quantity) }
        totalInvestment  = holdings.reduce(0) { $0 + ($1.avgPrice * $1.quantity) }
        totalPNL         = currentValue - totalInvestment
        todaysPNL        = holdings.reduce(0) { $0 + (($1.close - $1.ltp) * $1.quantity) }
    }
 
    var totalPNLPercentage: Double {
        guard totalInvestment != 0 else { return 0 }
        return (totalPNL / totalInvestment) * 100
    }
}

