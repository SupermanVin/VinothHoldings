import UIKit

import UIKit

final class SummaryView: UIView {

    // MARK: - Title / Value labels
    private let currentTitle = UILabel()
    private let currentValue = UILabel()

    private let investTitle  = UILabel()
    private let investValue  = UILabel()

    private let todayTitle   = UILabel()
    private let todayValue   = UILabel()

    private let totalTitle   = UILabel()
    private let totalValue   = UILabel()

    // Chevron for expand/collapse on the Total P&L row
    private let chevronView = UIImageView()

    // Rows / layout
    private let vStack = UIStackView()
    private var currentRow: UIStackView!
    private var investRow: UIStackView!
    private var todayRow: UIStackView!
    private var totalRow: UIStackView!
    private let divider = UIView()

    // State
    private(set) var isExpanded = true

    // MARK: - Init
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    // MARK: - Public
    func configure(currentValue: Double,
                   totalInvestment: Double,
                   totalPNL: Double,
                   todaysPNL: Double,
                   totalPNLPercent: Double) {

        // Right-side values
        self.currentValue.text = formatINR(currentValue)
        self.investValue.text  = formatINR(totalInvestment)

        self.todayValue.text   = (todaysPNL >= 0 ? "" : "-") + formatINR(abs(todaysPNL))
        self.todayValue.textColor = todaysPNL >= 0 ? .systemGreen : .systemRed

        let totalString = "\(totalPNL >= 0 ? "" : "-")\(formatINR(abs(totalPNL))) (\(String(format: "%.2f", totalPNLPercent))%)"
        self.totalValue.text = totalString
        self.totalValue.textColor = totalPNL >= 0 ? .systemGreen : .systemRed
    }

    /// Optional external control
    func setExpanded(_ expanded: Bool) {
        isExpanded = expanded
        updateRowsVisibility()
        updateChevron()
    }

    // MARK: - Setup
    private func setupUI() {
        // Card style
        backgroundColor = .secondarySystemBackground
        layer.cornerRadius = 14
        layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        layer.masksToBounds = true

        // Titles (left)
        [currentTitle, investTitle, todayTitle, totalTitle].forEach {
            $0.font = .systemFont(ofSize: 14)
            $0.textColor = .secondaryLabel
        }
        currentTitle.text = "Current value*"
        investTitle.text  = "Total investment*"
        todayTitle.text   = "Today’s Profit & Loss*"
        totalTitle.text   = "Profit & Loss*"

        // Values (right)
        [currentValue, investValue, todayValue, totalValue].forEach {
            $0.font = .systemFont(ofSize: 14, weight: .medium)
            $0.textColor = .label
            $0.textAlignment = .right
            $0.setContentCompressionResistancePriority(.required, for: .horizontal)
        }

        // Chevron
        chevronView.contentMode = .scaleAspectFit
        updateChevron()

        // Build rows
        currentRow = makeRow(titleView: currentTitle, valueView: currentValue)
        investRow  = makeRow(titleView: investTitle,  valueView: investValue)
        todayRow   = makeRow(titleView: todayTitle,   valueView: todayValue)

        divider.backgroundColor = .separator
        divider.translatesAutoresizingMaskIntoConstraints = false
        divider.heightAnchor.constraint(equalToConstant: 1.0 / UIScreen.main.scale).isActive = true

        // Total row = title + chevron on left, value on right
        let totalTitleWithChevron = UIStackView(arrangedSubviews: [totalTitle, chevronView])
        totalTitleWithChevron.axis = .horizontal
        totalTitleWithChevron.alignment = .center
        totalTitleWithChevron.spacing = 6

        totalRow = makeRow(titleView: totalTitleWithChevron, valueView: totalValue)
        totalRow.isUserInteractionEnabled = true
        totalRow.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(toggleTapped)))

        // Vertical stack
        vStack.axis = .vertical
        vStack.spacing = 10
        vStack.translatesAutoresizingMaskIntoConstraints = false

        [currentRow, investRow, todayRow, divider, totalRow].forEach { vStack.addArrangedSubview($0) }

        addSubview(vStack)
        NSLayoutConstraint.activate([
            vStack.topAnchor.constraint(equalTo: topAnchor, constant: 12),
            vStack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            vStack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            vStack.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -12)
        ])

        // Initial expanded state
        setExpanded(true)
    }

    private func makeRow(titleView: UIView, valueView: UIView) -> UIStackView {
        // Spacer in middle pushes value to right
        let row = UIStackView(arrangedSubviews: [titleView, UIView(), valueView])
        row.axis = .horizontal
        row.alignment = .center
        row.spacing = 8
        return row
    }

    // MARK: - Expand/Collapse
    @objc private func toggleTapped() {
        setExpanded(!isExpanded)
    }

    private func updateRowsVisibility() {
        // Keep Total row always visible; hide details when collapsed
        currentRow.isHidden = !isExpanded
        investRow.isHidden  = !isExpanded
        todayRow.isHidden   = !isExpanded
        divider.isHidden    = !isExpanded
        setNeedsLayout()
    }

    private func updateChevron() {
        let symbolName = isExpanded ? "chevron.up" : "chevron.down"
        let config = UIImage.SymbolConfiguration(pointSize: 12, weight: .semibold)
        let image = UIImage(systemName: symbolName, withConfiguration: config)?
            .withTintColor(.secondaryLabel, renderingMode: .alwaysOriginal)
        chevronView.image = image
    }

    // MARK: - Formatting
    private func formatINR(_ value: Double) -> String {
        let f = NumberFormatter()
        f.locale = Locale(identifier: "en_IN")  // Indian grouping
        f.numberStyle = .currency
        f.currencySymbol = "₹"
        f.maximumFractionDigits = 2
        return f.string(from: NSNumber(value: value)) ?? "₹0.00"
    }
}
