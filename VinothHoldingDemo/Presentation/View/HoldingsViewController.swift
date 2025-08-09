import UIKit

// MARK: - Feature constants
enum HoldingsConstants {
    enum Layout {
        static let headerHeight: CGFloat = 56 + 46 + 1
        static let tableTopInset: CGFloat = 6
        static let estimatedRowHeight: CGFloat = 64
    }

    enum Reuse {
        static let holdingCell = String(describing: HoldingCell.self)
    }

    enum Header {
        static let defaultSelectedTabIndex = 1
    }

    enum Shadow {
        static let color: CGColor = UIColor.black.cgColor
        static let opacity: Float = 0.08
        static let radius: CGFloat = 8
        static let offset: CGSize = .init(width: 0, height: -2)
    }
}

final class HoldingsViewController: UIViewController, UITableViewDataSource, UITableViewDelegate {

    // Injected
    private let viewModel: HoldingsViewModel

    // UI
    private let headerView = PortfolioHeaderView()
    private let summaryView = SummaryView()
    private let tableView = UITableView(frame: .zero, style: .plain)
    private var isExpanded = true

    // MARK: - DI Init
    init(viewModel: HoldingsViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationController?.setNavigationBarHidden(true, animated: false)
        view.backgroundColor = .systemBackground
        Task { await viewModel.fetchHoldings() }
        setupUI()
        bindViewModel()
    }

    // MARK: - UI
    private func setupUI() {
        // Header
        view.addSubview(headerView)
        headerView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            headerView.topAnchor.constraint(equalTo: view.topAnchor),
            headerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            headerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            headerView.heightAnchor.constraint(equalToConstant: HoldingsConstants.Layout.headerHeight)
        ])
        headerView.delegate = self
        headerView.selectTab(index: HoldingsConstants.Header.defaultSelectedTabIndex, animated: false)

        // Summary (bottom card)
        view.addSubview(summaryView)
        summaryView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            summaryView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            summaryView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            summaryView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor)
        ])
        summaryView.layer.shadowColor = HoldingsConstants.Shadow.color
        summaryView.layer.shadowOpacity = HoldingsConstants.Shadow.opacity
        summaryView.layer.shadowRadius = HoldingsConstants.Shadow.radius
        summaryView.layer.shadowOffset = HoldingsConstants.Shadow.offset
        summaryView.layer.masksToBounds = false

        // Table
        tableView.dataSource = self
        tableView.delegate = self
        tableView.backgroundColor = .systemBackground
        tableView.separatorStyle = .none
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = HoldingsConstants.Layout.estimatedRowHeight
        tableView.register(HoldingCell.self, forCellReuseIdentifier: HoldingsConstants.Reuse.holdingCell)

        view.addSubview(tableView)
        tableView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: headerView.bottomAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: summaryView.topAnchor)
        ])

        tableView.contentInset.top = HoldingsConstants.Layout.tableTopInset
    }

    @objc private func toggleExpand() {
        isExpanded.toggle()
        summaryView.setExpanded(isExpanded)
    }

    private func bindViewModel() {
        viewModel.onDataUpdated = { [weak self] in
            guard let self else { return }
            summaryView.configure(
                currentValue: viewModel.currentValue,
                totalInvestment: viewModel.totalInvestment,
                totalPNL: viewModel.totalPNL,
                todaysPNL: viewModel.todaysPNL,
                totalPNLPercent: viewModel.totalPNLPercentage
            )
            tableView.reloadData()
        }
    }

    // MARK: - UITableViewDataSource
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        viewModel.holdings.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(
            withIdentifier: HoldingsConstants.Reuse.holdingCell,
            for: indexPath
        ) as? HoldingCell else {
            return UITableViewCell()
        }
        cell.configure(with: viewModel.holdings[indexPath.row])
        return cell
    }
}
