import UIKit

final class HoldingCell: UITableViewCell {
    private let symbolLabel = UILabel()
    private let ltpLabel = UILabel()
    private let qtyLabel = UILabel()
    private let pnlLabel = UILabel()
    private let vStack = UIStackView()
    private let topRow = UIStackView()
    private let bottomRow = UIStackView()
    private let divider = UIView()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.backgroundColor = .systemBackground

        symbolLabel.font = .systemFont(ofSize: 15, weight: .semibold)
        symbolLabel.textColor = .label

        ltpLabel.font = .systemFont(ofSize: 14)
        ltpLabel.textColor = .secondaryLabel

        qtyLabel.font = .systemFont(ofSize: 12)
        qtyLabel.textColor = .secondaryLabel

        pnlLabel.font = .systemFont(ofSize: 14, weight: .semibold)

        topRow.axis = .horizontal
        topRow.distribution = .fill
        topRow.alignment = .center
        topRow.addArrangedSubview(symbolLabel)
        topRow.addArrangedSubview(UIView())   // spacer
        topRow.addArrangedSubview(ltpLabel)

        bottomRow.axis = .horizontal
        bottomRow.alignment = .center
        bottomRow.addArrangedSubview(qtyLabel)
        bottomRow.addArrangedSubview(UIView()) // spacer
        bottomRow.addArrangedSubview(pnlLabel)

        vStack.axis = .vertical
        vStack.spacing = 6
        vStack.translatesAutoresizingMaskIntoConstraints = false
        vStack.addArrangedSubview(topRow)
        vStack.addArrangedSubview(bottomRow)

        divider.backgroundColor = .separator
        divider.translatesAutoresizingMaskIntoConstraints = false

        contentView.addSubview(vStack)
        contentView.addSubview(divider)

        NSLayoutConstraint.activate([
            vStack.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            vStack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            vStack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            vStack.bottomAnchor.constraint(equalTo: divider.topAnchor, constant: -12),

            divider.heightAnchor.constraint(equalToConstant: 1.0 / UIScreen.main.scale),
            divider.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            divider.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            divider.bottomAnchor.constraint(equalTo: contentView.bottomAnchor)
        ])
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func configure(with h: Holding) {
        symbolLabel.text = h.symbol
        ltpLabel.text = "LTP: \(CurrencyFormatter.inr(h.ltp))"
        qtyLabel.text = "NET QTY: \(Int(h.quantity))"

        let pnl = (h.ltp - h.avgPrice) * h.quantity
        pnlLabel.text = "P&L: \(CurrencyFormatter.inr(abs(pnl)))"
        pnlLabel.textColor = pnl >= 0 ? .systemGreen : .systemRed
        pnlLabel.text = (pnl >= 0 ? "P&L: " : "P&L: -") + CurrencyFormatter.inr(abs(pnl))
    }
}



